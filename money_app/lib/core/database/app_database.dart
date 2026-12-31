import 'package:drift/drift.dart';

import 'connection/connection.dart';
import 'tables/sync_tables.dart';

part 'app_database.g.dart';

/// Main application database using Drift
@DriftDatabase(
  tables: [
    TransactionsTable,
    WalletsTable,
    CategoriesTable,
    BudgetsTable,
    CachedRecordsTable,
    PhotosTable,
    SyncQueue,
    SyncHistory,
    SyncMetadata,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  /// v2: bỏ khái niệm "sổ" (book) — giao dịch/ngân sách gắn thẳng vào ví.
  /// v3: nền cho offline-first — tiền lưu bằng số nguyên, thêm cột đồng bộ.
  /// v4: ngân sách lưu được ở máy; bỏ cột số dư ví vì số dư nay tính ra.
  /// v5: danh mục nhớ tên nhóm để màn chọn danh mục gom thành thẻ.
  /// v6: ví có thêm ghi chú tự do.
  /// v7: danh mục có thêm danh mục cha (tối đa 2 cấp).
  /// v8: ví có thêm số tiền/hạn mục tiêu — không còn bảng mục tiêu riêng, một ví tiết
  /// kiệm CHÍNH LÀ một mục tiêu.
  /// v9: ngân sách bỏ month/year, thay bằng startDate/endDate + periodType (tuần/tháng/
  /// quý/năm/tuỳ chỉnh) và isRecurring — cho phép ngân sách lặp lại theo đúng kỳ đã chọn.
  /// v10: danh mục phân biệt có sẵn/tự tạo và đang ẩn hay không.
  /// v11: bản sao nhắc nhở, giao dịch định kỳ, nhóm danh mục để dùng lúc không có mạng.
  /// v12: ví người khác chia sẻ cho mình — quyền, tên chủ ví, người ghi giao dịch, và danh
  /// mục riêng của chủ ví.
  /// v16: ảnh đính kèm của giao dịch.
  @override
  int get schemaVersion => 17;

  // For testing
  AppDatabase.forTesting(super.e);

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Cache cục bộ dựng lại từ server ở lần đồng bộ kế tiếp, nên tạo lại bảng
          // theo schema mới thay vì cố chuyển đổi dữ liệu cũ đã hết ý nghĩa.
          await m.deleteTable('books_table');
          await m.drop(transactionsTable);
          await m.drop(budgetsTable);
          await m.drop(walletsTable);
          await m.createAll();
        }

        if (from < 3) {
          // Lần cuối cùng được phép xoá đi làm lại.
          //
          // Tới v3 các bảng này vẫn chỉ là cache đọc: mọi thứ trong đó đều tải lại
          // được từ server, nên đổi kiểu cột tiền bằng cách dựng lại bảng vừa an toàn
          // vừa gọn hơn là nhân 100 từng dòng dữ liệu cũ.
          //
          // Từ v4 trở đi thì KHÔNG còn làm thế được nữa: khi đường ghi đã đi qua
          // outbox, bảng local giữ những giao dịch người dùng tạo lúc không có mạng và
          // chưa từng lên server — xoá bảng là mất trắng. Mọi migration sau này phải
          // giữ nguyên dữ liệu.
          await m.drop(transactionsTable);
          await m.drop(walletsTable);
          await m.drop(categoriesTable);
          await m.drop(budgetsTable);
          await m.createAll();

          // createAll dựng thẳng schema mới nhất, nên mọi bước sau đã có sẵn — chạy
          // tiếp là thêm một cột đã tồn tại và migration ném lỗi.
          return;
        }

        if (from < 4) {
          // Bảng ngân sách chưa từng có ai ghi vào (tới v3 vẫn chưa có local
          // datasource), nên chắc chắn rỗng và dựng lại được. Cột cũ period/startDate
          // là tàn dư của thiết kế trước, thay bằng month/year mà app thật sự dùng.
          await m.drop(budgetsTable);
          await m.createTable(budgetsTable);

          // Ví thì đã có dữ liệu thật, nên bỏ cột phải giữ nguyên các dòng — đây là
          // kiểu migration bắt buộc từ nay về sau.
          // TableMigration là API drift còn đánh dấu experimental, nhưng đây là cách
          // duy nhất drift cho phép bỏ cột mà giữ dữ liệu. Bỏ qua cảnh báo có chủ đích
          // để `dart analyze` sạch — nếu drift đổi API thì chỗ này sẽ báo lỗi biên dịch.
          //
          // newColumns PHẢI liệt kê đủ mọi cột thêm sau này (note, targetAmount,
          // targetDate): thiếu một cột ở đây thì drift tưởng nó có sẵn từ đời v3, viết
          // thẳng tên cột (vd. "target_amount") vào câu SELECT copy dữ liệu — bảng cũ
          // không có cột đó, và SQLite lặng lẽ coi định danh trong ngoặc kép không khớp
          // cột nào là một CHUỖI VĂN BẢN thay vì báo lỗi, nên mọi dòng ví cũ bị gán giá
          // trị đúng bằng tên cột. Với cột số (targetAmount) thì đọc lại ném lỗi ngay;
          // với cột chữ (note) thì lỗi này âm thầm nên rất dễ lọt qua test.
          // ignore: experimental_member_use
          await m.alterTable(TableMigration(
            walletsTable,
            newColumns: [
              walletsTable.note,
              walletsTable.targetAmount,
              walletsTable.targetDate,
              walletsTable.sharePermission,
              walletsTable.ownerName,
              walletsTable.creditLimit,
              walletsTable.statementDay,
              walletsTable.paymentDueDay,
              walletsTable.sortOrder,
              walletsTable.hiddenCategoryIds,
            ],
          ));
        }

        if (from < 5) {
          // Thêm cột thì giữ nguyên dữ liệu; danh mục cũ để trống tên nhóm cho tới
          // lượt đồng bộ kế tiếp.
          await m.addColumn(categoriesTable, categoriesTable.groupName);
        }

        if (from >= 4 && from < 6 && !await _hasColumn('wallets_table', 'note')) {
          // Ai nâng cấp từ trước v4 đã có cột này rồi: bước "from < 4" ở trên dựng lại
          // walletsTable bằng đúng định nghĩa Table mới nhất tại thời điểm chạy (kể cả
          // cột note thêm sau này), nên thêm lại ở đây sẽ báo "duplicate column".
          //
          // Kiểm tồn tại trước khi thêm chứ không chỉ dựa vào khoảng "from": một máy
          // từng chạy bản migration lỗi trước đây (thêm cột thành công nhưng lượt nâng
          // cấp bị ngắt giữa chừng, "from" ghi lại chưa kịp cập nhật) sẽ vẫn rơi vào
          // đúng khoảng này và báo lỗi y hệt nếu chỉ xét "from".
          await m.addColumn(walletsTable, walletsTable.note);
        }

        if (from < 7) {
          // categoriesTable chưa từng bị dựng lại bằng TableMigration ở bước nào khác,
          // nên không dính bẫy "duplicate column" như wallets_table.note ở trên.
          await m.addColumn(categoriesTable, categoriesTable.parentCategoryId);
          await m.addColumn(categoriesTable, categoriesTable.parentCategoryName);
        }

        if (from >= 4 && from < 8 && !await _hasColumn('wallets_table', 'target_amount')) {
          // Cùng bẫy như wallets_table.note ở trên: máy nâng cấp từ trước v4 đã có
          // cột này rồi vì bước "from < 4" dựng lại wallets_table bằng đúng định nghĩa
          // Table mới nhất tại thời điểm chạy (kể cả hai cột mục tiêu thêm sau này).
          //
          // Chặn thêm bằng "from >= 4": gọi _hasColumn ngay sau khi TableMigration vừa
          // chạy trong cùng một lượt nâng cấp (đường từ v2/v3) làm hỏng transaction của
          // drift, ném lỗi đọc sai kiểu cột ở bước sau — tránh hẳn bằng cách không gọi.
          await m.addColumn(walletsTable, walletsTable.targetAmount);
          await m.addColumn(walletsTable, walletsTable.targetDate);
        }

        if (from < 9 &&
            await _hasTable('budgets_table') &&
            !await _hasColumn('budgets_table', 'period_type')) {
          // Điều kiện cuối chặn "duplicate column": đường nâng cấp từ v2/v3 dựng lại
          // budgets_table bằng createAll()/createTable() ở các bước "from < 2"/"from < 4"
          // phía trên, dùng đúng định nghĩa Table MỚI NHẤT tại thời điểm chạy — nghĩa là
          // period_type đã có sẵn từ đó, thêm lại ở đây sẽ báo trùng cột, giống hệt bẫy
          // đã gặp với wallets_table.note/targetAmount.
          //
          // Bốn cột đều thêm bằng SQL thô, không qua API gõ-kiểu của Drift (addColumn
          // đòi generic khớp GeneratedColumn<Object>, không nhận trực tiếp IntColumn/
          // BoolColumn ở phiên bản drift đang dùng).
          //
          // periodType/isRecurring có DEFAULT ngay trong câu ALTER nên dòng cũ tự nhận
          // giá trị mặc định (kỳ tháng, không lặp lại) — đúng ý nghĩa của mọi ngân sách
          // trước đây.
          await customStatement(
            'ALTER TABLE budgets_table ADD COLUMN period_type INTEGER NOT NULL DEFAULT 2',
          );
          await customStatement(
            'ALTER TABLE budgets_table ADD COLUMN is_recurring INTEGER NOT NULL DEFAULT 0',
          );

          // startDate/endDate thì không: cột NOT NULL không có default, mà bảng có thể
          // đã có dữ liệu (ngân sách tạo lúc offline, chưa từng lên server). Phải thêm
          // bằng SQL thô ở dạng nullable trước, vá xong mới coi là xong — nếu dùng API
          // gõ-kiểu của Drift ngay từ đầu (vd. db.select(budgetsTable)) thì nó đọc theo
          // định nghĩa Table MỚI (DateTime non-null) trong khi cột vừa thêm còn NULL,
          // và ném lỗi ngay tại dòng chưa kịp vá.
          await customStatement('ALTER TABLE budgets_table ADD COLUMN start_date INTEGER');
          await customStatement('ALTER TABLE budgets_table ADD COLUMN end_date INTEGER');

          // Mọi ngân sách trước đây đều là kỳ tháng: StartDate là ngày 1, EndDate là
          // ngày cuối của đúng (month, year) đã lưu. month/year cũ để nguyên trong
          // bảng SQLite — Drift chỉ đọc những cột mà Table definition mới khai báo, cột
          // thừa không hại gì và không cần DROP COLUMN (SQLite chỉ hỗ trợ từ 3.35, rủi
          // ro tương thích ngược trên các bản sqlite3 cũ bó theo thiết bị).
          await customStatement('''
            UPDATE budgets_table
            SET
              start_date = CAST(strftime('%s', printf('%04d-%02d-01', year, month)) AS INTEGER),
              end_date = CAST(strftime('%s', date(printf('%04d-%02d-01', year, month), '+1 month', '-1 day')) AS INTEGER)
          ''');
        }

        if (from < 10) {
          // Mặc định true đúng với mọi dòng cũ: app trước đây chưa cho tự tạo hay ẩn
          // danh mục. Kiểm tồn tại vì lượt nâng cấp trước có thể bị ngắt giữa hai cột.
          if (!await _hasColumn('categories_table', 'is_system')) {
            await m.addColumn(categoriesTable, categoriesTable.isSystem);
          }
          if (!await _hasColumn('categories_table', 'is_active')) {
            await m.addColumn(categoriesTable, categoriesTable.isActive);
          }
        }

        if (from < 11) await m.createTable(cachedRecordsTable);

        if (from < 12) {
          // Đi từ v3 thì bước "from < 4" đã dựng lại wallets_table theo định nghĩa mới nhất,
          // và cũng không được gọi _hasColumn sau nó — xem chú thích ở bước v8.
          if (from >= 4 &&
              await _hasTable('wallets_table') &&
              !await _hasColumn('wallets_table', 'share_permission')) {
            await m.addColumn(walletsTable, walletsTable.sharePermission);
            await m.addColumn(walletsTable, walletsTable.ownerName);
          }
          if (await _hasTable('transactions_table') &&
              !await _hasColumn('transactions_table', 'created_by_name')) {
            await m.addColumn(transactionsTable, transactionsTable.createdByName);
          }
          if (!await _hasColumn('categories_table', 'owner_id')) {
            await m.addColumn(categoriesTable, categoriesTable.ownerId);
          }
        }

        if (from < 13 &&
            await _hasTable('transactions_table') &&
            !await _hasColumn('transactions_table', 'counterparty')) {
          await m.addColumn(transactionsTable, transactionsTable.counterparty);
          await m.addColumn(transactionsTable, transactionsTable.dueDate);
        }

        if (from < 14 && await _hasTable('transactions_table')) {
          // Kiểm từng cột: lượt nâng cấp trước có thể bị ngắt giữa hai cột.
          if (!await _hasColumn('transactions_table', 'exclude_from_report')) {
            await m.addColumn(transactionsTable, transactionsTable.excludeFromReport);
          }
          if (!await _hasColumn('transactions_table', 'event_id')) {
            await m.addColumn(transactionsTable, transactionsTable.eventId);
          }
        }

        // "from >= 4": cùng bẫy với các cột ví thêm ở v8 và v12.
        if (from >= 4 && from < 15 && await _hasTable('wallets_table')) {
          for (final (name, column) in [
            ('credit_limit', walletsTable.creditLimit),
            ('statement_day', walletsTable.statementDay),
            ('payment_due_day', walletsTable.paymentDueDay),
            ('sort_order', walletsTable.sortOrder),
            ('hidden_category_ids', walletsTable.hiddenCategoryIds),
          ]) {
            if (!await _hasColumn('wallets_table', name)) await m.addColumn(walletsTable, column);
          }
        }

        if (from < 16) {
          if (await _hasTable('transactions_table') &&
              !await _hasColumn('transactions_table', 'photo_ids')) {
            await m.addColumn(transactionsTable, transactionsTable.photoIds);
          }
          if (!await _hasTable('photos_table')) await m.createTable(photosTable);
        }

        if (from < 17 && await _hasTable('budgets_table')) {
          for (final (name, column) in [
            ('extra_category_ids', budgetsTable.extraCategoryIds),
            ('is_remaining', budgetsTable.isRemaining),
          ]) {
            if (!await _hasColumn('budgets_table', name)) await m.addColumn(budgetsTable, column);
          }
        }
      },
    );
  }

  /// Dùng khi một bước migration không thể chỉ dựa vào "from" để biết cột đã có hay
  /// chưa — xem chú thích ở bước thêm `wallets_table.note`.
  Future<bool> _hasColumn(String table, String column) async {
    final rows = await customSelect(
      'SELECT 1 FROM pragma_table_info(?) WHERE name = ?',
      variables: [Variable.withString(table), Variable.withString(column)],
    ).get();
    return rows.isNotEmpty;
  }

  /// Mọi máy thật đi từ v4 trở lên đều đã có `budgets_table` (bước "from &lt; 4" tạo nó
  /// vô điều kiện), nên đây chỉ là lớp bảo vệ cho trường hợp lý thuyết bảng chưa từng
  /// tồn tại — tránh ALTER TABLE ném lỗi "no such table".
  Future<bool> _hasTable(String table) async {
    final rows = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(table)],
    ).get();
    return rows.isNotEmpty;
  }
}

// ========== TABLE DEFINITIONS ==========

/// Cột chung cho các bảng nghiệp vụ có đồng bộ với server.
///
/// - [remoteUpdatedAt] là mốc do **server** đóng dấu, dùng làm con trỏ cho lần đồng bộ
///   delta kế tiếp. Không dùng giờ máy: đồng hồ hai bên lệch nhau là bỏ sót bản ghi.
/// - [isDeleted] là bia mộ. Xoá thẳng dòng thì máy này quên mất là đã từng xoá, và lần
///   đồng bộ sau server gửi bản ghi đó xuống lại.
/// - [isSynced] false = có thay đổi tại máy chưa đẩy lên được, để giao diện đánh dấu
///   và để lúc đồng bộ biết bản ghi nào cần đẩy.
mixin _SyncColumns on Table {
  DateTimeColumn get remoteUpdatedAt => dateTime().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isSynced => boolean().withDefault(const Constant(true))();
}

/// Transactions table
List<String> splitPhotoIds(String stored) => stored.isEmpty ? const [] : stored.split(',');

class TransactionsTable extends Table with _SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get transactionId => text().unique()();
  TextColumn get walletId => text()();

  /// Null với hai vế chuyển tiền.
  TextColumn get categoryId => text().nullable()();
  TextColumn get description => text()();

  /// Số nguyên phần trăm đơn vị — xem [Money].
  IntColumn get amount => integer()();
  IntColumn get transactionType => integer()(); // 1 = income, 2 = expense
  DateTimeColumn get transactionDate => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get transferGroupId => text().nullable()();
  TextColumn get counterWalletId => text().nullable()();

  /// Người vay hoặc cho vay và ngày hẹn trả, chỉ có ở khoản vay/nợ.
  TextColumn get counterparty => text().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();

  /// Tên người ghi trong ví dùng chung; null = chính mình ghi.
  TextColumn get createdByName => text().nullable()();

  /// Không tính vào báo cáo, ngân sách và tổng thu/chi; số dư ví vẫn tính.
  BoolColumn get excludeFromReport => boolean().withDefault(const Constant(false))();
  TextColumn get eventId => text().nullable()();

  /// Id các ảnh server đang giữ, cách nhau bằng dấu phẩy. Ảnh chưa gửi nằm ở [PhotosTable].
  TextColumn get photoIds => text().withDefault(const Constant(''))();
  BoolColumn get isRecurring => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Wallets table
class WalletsTable extends Table with _SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get walletId => text().unique()();
  TextColumn get customerId => text().nullable()();
  TextColumn get name => text()();

  /// Số dư ban đầu khi tạo ví.
  ///
  /// Không có cột "số dư hiện tại": số dư là số **tính ra** từ đây cộng giao dịch trong
  /// máy (xem `FinanceCalculator.walletBalance`). Một cột lưu sẵn sẽ sai ngay lần đầu
  /// người dùng ghi giao dịch lúc không có mạng.
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('VND'))();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  IntColumn get walletType => integer().withDefault(const Constant(1))();
  TextColumn get bankName => text().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get excludeFromTotal =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  /// Số tiền mục tiêu nếu ví này đang được dùng làm mục tiêu tiết kiệm; null = ví
  /// thường. Không có bảng mục tiêu riêng — một ví tiết kiệm CHÍNH LÀ một mục tiêu.
  IntColumn get targetAmount => integer().nullable()();

  /// Hạn hoàn thành; null = không đặt hạn.
  DateTimeColumn get targetDate => dateTime().nullable()();

  /// Quyền của mình trên ví người khác chia sẻ: 1 = chỉ xem, 2 = được ghi giao dịch.
  /// Null = ví của mình. Lúc đó [customerId] là id chủ ví.
  IntColumn get sharePermission => integer().nullable()();
  TextColumn get ownerName => text().nullable()();

  /// Hạn mức thẻ tín dụng, số nguyên phần trăm đơn vị như mọi cột tiền.
  IntColumn get creditLimit => integer().nullable()();
  IntColumn get statementDay => integer().nullable()();
  IntColumn get paymentDueDay => integer().nullable()();

  /// Thứ tự tự xếp; null = chưa xếp.
  IntColumn get sortOrder => integer().nullable()();

  /// Danh mục bị tắt ở ví này, cách nhau bằng dấu phẩy.
  TextColumn get hiddenCategoryIds => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Categories table
class CategoriesTable extends Table with _SyncColumns {
  IntColumn get id => integer().autoIncrement()();

  /// Duy nhất: thiếu ràng buộc này thì mỗi lần đồng bộ lại chèn thêm một bản sao của
  /// cùng một danh mục.
  TextColumn get categoryId => text().unique()();
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  IntColumn get type => integer()(); // 1 = income, 2 = expense, 3 = both

  /// Tên nhóm, để màn chọn danh mục gom thành từng thẻ mà không phải hỏi API.
  TextColumn get groupName => text().nullable()();

  /// Id danh mục cha nếu đây là danh mục con — null là cấp cao nhất. Tối đa 2 cấp.
  TextColumn get parentCategoryId => text().nullable()();

  /// Tên danh mục cha, kèm sẵn để hiển thị mà không phải tra thêm.
  TextColumn get parentCategoryName => text().nullable()();

  /// False = người dùng tự tạo, sửa/xoá được.
  BoolColumn get isSystem => boolean().withDefault(const Constant(true))();

  /// Người đang chia sẻ ví cho mình, khi đây là danh mục riêng của họ. Chỉ để hiện tên,
  /// icon trong ví của người đó — không phải danh mục của mình.
  TextColumn get ownerId => text().nullable()();

  /// False = đang ẩn khỏi các màn chọn.
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Budgets table
class BudgetsTable extends Table with _SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get budgetId => text().unique()();
  TextColumn get name => text()();

  /// Null = ngân sách áp dụng cho mọi ví.
  TextColumn get walletId => text().nullable()();

  /// Null = áp cho mọi danh mục, hoặc cho các danh mục còn lại nếu [isRemaining].
  TextColumn get categoryId => text().nullable()();

  /// Các danh mục khác cùng chung hạn mức, cách nhau dấu phẩy.
  TextColumn get extraCategoryIds => text().withDefault(const Constant(''))();

  BoolColumn get isRemaining => boolean().withDefault(const Constant(false))();

  /// Hạn mức, số nguyên phần trăm đơn vị — xem [Money].
  ///
  /// Không lưu số đã tiêu: nó được tính lại từ bảng giao dịch mỗi lần đọc, nếu không
  /// thì ghi thêm một khoản chi lúc offline là hai con số lệch nhau ngay.
  IntColumn get amount => integer()();

  /// Loại tiền của ngân sách. Không có cột này thì không thể lọc trước khi cộng, và
  /// một khoản chi 40 USD sẽ được cộng thẳng vào ngân sách VND.
  TextColumn get currency => text().withDefault(const Constant('VND'))();

  /// [BudgetPeriodType] dạng int — tuần/tháng/quý/năm/tuỳ chỉnh.
  IntColumn get periodType => integer().withDefault(const Constant(2))();

  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();

  /// Hết kỳ này thì server tự tạo kỳ kế tiếp — chỉ để hiển thị, việc sinh kỳ mới là
  /// job nền phía server, máy không tự làm.
  BoolColumn get isRecurring => boolean().withDefault(const Constant(false))();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bản ghi lưu nguyên JSON — xem `RecordCache`.
class CachedRecordsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get recordId => text()();
  TextColumn get json => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isSynced => boolean().withDefault(const Constant(true))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {entityType, recordId},
      ];
}
