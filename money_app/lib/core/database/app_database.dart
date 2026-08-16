import 'package:drift/drift.dart';

import 'connection/connection.dart';
import 'tables/sync_tables.dart';

part 'app_database.g.dart';

/// Main application database using Drift
@DriftDatabase(tables: [
  TransactionsTable,
  WalletsTable,
  CategoriesTable,
  BudgetsTable,
  SyncQueue,
  SyncHistory,
  SyncMetadata,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  /// v2: bỏ khái niệm "sổ" (book) — giao dịch/ngân sách gắn thẳng vào ví.
  /// v3: nền cho offline-first — tiền lưu bằng số nguyên, thêm cột đồng bộ.
  @override
  int get schemaVersion => 3;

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
        }
      },
    );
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

  /// Số dư server báo lần gần nhất, tính bằng số nguyên phần trăm đơn vị.
  ///
  /// Tạm giữ để giai đoạn này không đổi hành vi. Giai đoạn 3 sẽ bỏ hẳn: khi client tự
  /// tính, số dư phải suy ra từ [initialBalance] cộng giao dịch trong máy, chứ một cột
  /// lưu sẵn sẽ sai ngay lần đầu người dùng ghi giao dịch lúc không có mạng.
  IntColumn get balance => integer().withDefault(const Constant(0))();

  /// Số dư ban đầu khi tạo ví — đây mới là dữ liệu thật của ví.
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('VND'))();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  IntColumn get walletType => integer().withDefault(const Constant(1))();
  TextColumn get bankName => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get excludeFromTotal => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();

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
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Budgets table
class BudgetsTable extends Table with _SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get budgetId => text().unique()();

  /// Null = ngân sách áp dụng cho mọi ví.
  TextColumn get walletId => text().nullable()();
  TextColumn get categoryId => text().nullable()();

  /// Số nguyên phần trăm đơn vị — xem [Money].
  IntColumn get amount => integer()();

  /// Loại tiền của ngân sách. Không có cột này thì không thể lọc trước khi cộng, và
  /// một khoản chi 40 USD sẽ được cộng thẳng vào ngân sách VND.
  TextColumn get currency => text().withDefault(const Constant('VND'))();
  TextColumn get period => text()(); // monthly, weekly, yearly
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
