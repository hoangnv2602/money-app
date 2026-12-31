import 'package:drift/drift.dart' show Value;
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:sqlite3/sqlite3.dart';

/// Dựng lại đúng schema v2 rồi mở app lên để chạy thật bước nâng cấp v2 -> v3.
///
/// Migration là thứ chạy trên máy người dùng và không quay lại được, nên không thể chỉ
/// đọc code rồi tin là đúng.
void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('money_app_migration');
    file = File('${dir.path}/app.db');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  /// Schema v2: tiền là REAL, chưa có cột đồng bộ.
  void createV2Database() {
    final db = sqlite3.open(file.path);

    db.execute('''
      CREATE TABLE transactions_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        transaction_id TEXT NOT NULL UNIQUE,
        wallet_id TEXT NOT NULL,
        category_id TEXT NULL,
        description TEXT NOT NULL,
        amount REAL NOT NULL,
        transaction_type INTEGER NOT NULL,
        transaction_date INTEGER NOT NULL,
        note TEXT NULL,
        transfer_group_id TEXT NULL,
        counter_wallet_id TEXT NULL,
        is_recurring INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NULL
      );
      CREATE TABLE wallets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        wallet_id TEXT NOT NULL UNIQUE,
        customer_id TEXT NULL,
        name TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0,
        initial_balance REAL NOT NULL DEFAULT 0,
        currency TEXT NOT NULL DEFAULT 'VND',
        icon TEXT NULL,
        color TEXT NULL,
        wallet_type INTEGER NOT NULL DEFAULT 1,
        bank_name TEXT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        exclude_from_total INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NULL
      );
      CREATE TABLE categories_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        category_id TEXT NOT NULL,
        name TEXT NOT NULL,
        icon TEXT NULL,
        color TEXT NULL,
        type INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      );
      CREATE TABLE budgets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        budget_id TEXT NOT NULL,
        wallet_id TEXT NULL,
        category_id TEXT NULL,
        amount REAL NOT NULL,
        period TEXT NOT NULL,
        start_date INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      );
    ''');

    // Một ít dữ liệu cache như trên máy người dùng thật.
    db.execute(
      "INSERT INTO transactions_table (transaction_id, wallet_id, description, "
      "amount, transaction_type, transaction_date, created_at) "
      "VALUES ('tx-cu', 'w-1', 'Giao dịch cũ', 10235000.0, 2, 0, 0)",
    );
    db.execute(
      "INSERT INTO wallets_table (wallet_id, name, created_at) VALUES ('w-1', 'Ví cũ', 0)",
    );

    db.execute('PRAGMA user_version = 2');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    db.dispose();
  }

  test(
    'nâng từ v2 lên bản mới nhất chạy được và cột tiền thành số nguyên',
    () async {
      createV2Database();

      final db = AppDatabase.forTesting(NativeDatabase(file));

      // Chạm vào database để Drift thực sự chạy migration.
      final transactions = await db.select(db.transactionsTable).get();

      expect(db.schemaVersion, 17);

      // Bảng cache được dựng lại nên rỗng — đúng như migration mô tả.
      expect(transactions, isEmpty);

      // Ghi lại bằng kiểu mới để chắc cột đã là INTEGER chứ không còn REAL.
      await db
          .into(db.transactionsTable)
          .insert(
            TransactionsTableCompanion.insert(
              transactionId: 'tx-moi',
              walletId: 'w-1',
              description: 'Giao dịch mới',
              amount: Money.toStorage(10235000),
              transactionType: 2,
              transactionDate: DateTime(2026, 8, 16),
            ),
          );

      final row = await db.select(db.transactionsTable).getSingle();
      expect(Money.fromStorage(row.amount), 10235000.0);
      expect(row.isSynced, isTrue);

      await db.close();
    },
  );

  test('mở lại lần nữa không chạy migration thêm lần nào', () async {
    createV2Database();

    var db = AppDatabase.forTesting(NativeDatabase(file));
    await db.select(db.walletsTable).get();
    await db
        .into(db.walletsTable)
        .insert(
          WalletsTableCompanion.insert(
            walletId: 'w-2',
            name: 'Ví sau nâng cấp',
          ),
        );
    await db.close();

    // Lần mở thứ hai mà lỡ chạy lại bước v3 thì ví vừa thêm sẽ bị xoá mất.
    db = AppDatabase.forTesting(NativeDatabase(file));
    final wallets = await db.select(db.walletsTable).get();

    expect(wallets.map((w) => w.walletId), contains('w-2'));

    await db.close();
  });

  /// Schema v3: ví còn cột balance, ngân sách còn period/startDate.
  void createV3Database() {
    final db = sqlite3.open(file.path);

    db.execute('''
      CREATE TABLE wallets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        wallet_id TEXT NOT NULL UNIQUE,
        customer_id TEXT NULL,
        name TEXT NOT NULL,
        balance INTEGER NOT NULL DEFAULT 0,
        initial_balance INTEGER NOT NULL DEFAULT 0,
        currency TEXT NOT NULL DEFAULT 'VND',
        icon TEXT NULL,
        color TEXT NULL,
        wallet_type INTEGER NOT NULL DEFAULT 1,
        bank_name TEXT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        exclude_from_total INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
      CREATE TABLE budgets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        budget_id TEXT NOT NULL UNIQUE,
        wallet_id TEXT NULL,
        category_id TEXT NULL,
        amount INTEGER NOT NULL,
        currency TEXT NOT NULL DEFAULT 'VND',
        period TEXT NOT NULL,
        start_date INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
      CREATE TABLE categories_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        category_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        icon TEXT NULL,
        color TEXT NULL,
        type INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
      CREATE TABLE transactions_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        transaction_id TEXT NOT NULL UNIQUE,
        wallet_id TEXT NOT NULL,
        category_id TEXT NULL,
        description TEXT NOT NULL,
        amount INTEGER NOT NULL,
        transaction_type INTEGER NOT NULL,
        transaction_date INTEGER NOT NULL,
        note TEXT NULL,
        transfer_group_id TEXT NULL,
        counter_wallet_id TEXT NULL,
        is_recurring INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
    ''');

    db.execute(
      "INSERT INTO wallets_table (wallet_id, name, balance, initial_balance, created_at) "
      "VALUES ('w-1', 'Ví phải giữ lại', 999, 200000000, 0)",
    );

    db.execute('PRAGMA user_version = 3');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    db.dispose();
  }

  test('nâng v3 lên v4 giữ nguyên ví, chỉ bỏ cột số dư', () async {
    createV3Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final wallets = await db.select(db.walletsTable).get();

    // Đây là điểm khác hẳn v2->v3: từ v4 migration KHÔNG được xoá dữ liệu nữa.
    expect(wallets, hasLength(1));
    expect(wallets.single.name, 'Ví phải giữ lại');
    expect(Money.fromStorage(wallets.single.initialBalance), 2000000.0);
    expect(wallets.single.hiddenCategoryIds, isEmpty);

    await db.close();
  });

  test('bảng ngân sách sau khi nâng cấp dùng được với cột mới', () async {
    createV3Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));

    await db
        .into(db.budgetsTable)
        .insert(
          BudgetsTableCompanion.insert(
            budgetId: 'b-1',
            name: 'Ăn uống',
            amount: Money.toStorage(4000000),
            // Drift luôn trả DateTime dạng giờ địa phương khi đọc lại (xem test nâng
            // v8 lên v9 bên dưới), và so sánh `==` của DateTime tính cả cờ utc/local
            // chứ không riêng mốc thời gian — ghi bằng local để so sánh khớp thẳng.
            startDate: DateTime(2026, 8, 1),
            endDate: DateTime(2026, 8, 31),
          ),
        );

    final row = await db.select(db.budgetsTable).getSingle();
    expect(row.startDate, DateTime(2026, 8, 1));
    expect(row.endDate, DateTime(2026, 8, 31));
    expect(Money.fromStorage(row.amount), 4000000.0);

    await db.close();
  });

  test('nâng v3 lên v5 thì danh mục có thêm cột tên nhóm', () async {
    createV3Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));

    await db.into(db.categoriesTable).insert(
          CategoriesTableCompanion.insert(
            categoryId: 'c-1',
            name: 'Cà phê',
            type: 2,
            groupName: const Value('Ăn uống'),
            // Bảng dựng tay ở fixture v3 không có DEFAULT cho created_at.
            createdAt: Value(DateTime(2026, 8, 1)),
          ),
        );

    final row = await db.select(db.categoriesTable).getSingle();
    expect(row.groupName, 'Ăn uống');

    await db.close();
  });

  /// Schema v5: ví chưa có cột ghi chú.
  void createV5Database() {
    final db = sqlite3.open(file.path);

    db.execute('''
      CREATE TABLE wallets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        wallet_id TEXT NOT NULL UNIQUE,
        customer_id TEXT NULL,
        name TEXT NOT NULL,
        initial_balance INTEGER NOT NULL DEFAULT 0,
        currency TEXT NOT NULL DEFAULT 'VND',
        icon TEXT NULL,
        color TEXT NULL,
        wallet_type INTEGER NOT NULL DEFAULT 1,
        bank_name TEXT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        exclude_from_total INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
      CREATE TABLE categories_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        category_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        icon TEXT NULL,
        color TEXT NULL,
        type INTEGER NOT NULL,
        group_name TEXT NULL,
        created_at INTEGER NOT NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
    ''');

    db.execute(
      "INSERT INTO wallets_table (wallet_id, name, initial_balance, created_at) "
      "VALUES ('w-1', 'Ví trước khi có ghi chú', 500000, 0)",
    );

    db.execute('PRAGMA user_version = 5');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    db.dispose();
  }

  test('nâng v5 lên v6 thì ví có thêm cột ghi chú, dữ liệu cũ giữ nguyên', () async {
    createV5Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final wallets = await db.select(db.walletsTable).get();

    expect(wallets, hasLength(1));
    expect(wallets.single.name, 'Ví trước khi có ghi chú');
    expect(wallets.single.note, isNull);

    await db
        .update(db.walletsTable)
        .write(const WalletsTableCompanion(note: Value('Ghi chú mới')));

    final row = await db.select(db.walletsTable).getSingle();
    expect(row.note, 'Ghi chú mới');

    await db.close();
  });

  /// Máy đã lỡ chạy qua bước thêm cột "note" một lần trước đó (ví dụ bản migration cũ
  /// còn lỗi thêm cột không điều kiện) nhưng "user_version" chưa kịp ghi lại là 6 —
  /// lần mở kế tiếp vẫn thấy "from < 6" và cố thêm cột lần nữa. Đây đúng là lỗi thật đã
  /// xảy ra: "duplicate column name: note".
  void createV5DatabaseWithNoteAlreadyAdded() {
    final db = sqlite3.open(file.path);

    db.execute('''
      CREATE TABLE wallets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        wallet_id TEXT NOT NULL UNIQUE,
        customer_id TEXT NULL,
        name TEXT NOT NULL,
        initial_balance INTEGER NOT NULL DEFAULT 0,
        currency TEXT NOT NULL DEFAULT 'VND',
        icon TEXT NULL,
        color TEXT NULL,
        wallet_type INTEGER NOT NULL DEFAULT 1,
        bank_name TEXT NULL,
        note TEXT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        exclude_from_total INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
      CREATE TABLE categories_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        category_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        icon TEXT NULL,
        color TEXT NULL,
        type INTEGER NOT NULL,
        group_name TEXT NULL,
        created_at INTEGER NOT NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
    ''');

    db.execute(
      "INSERT INTO wallets_table (wallet_id, name, initial_balance, note, created_at) "
      "VALUES ('w-1', 'Ví đã có cột note nhưng version chưa cập nhật', 500000, 'Đã có sẵn', 0)",
    );

    // Vẫn ghi 5, đúng như trạng thái kẹt giữa chừng mô tả ở trên.
    db.execute('PRAGMA user_version = 5');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    db.dispose();
  }

  test('cột ghi chú đã tồn tại sẵn thì nâng cấp không báo lỗi duplicate column', () async {
    createV5DatabaseWithNoteAlreadyAdded();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final wallets = await db.select(db.walletsTable).get();

    expect(wallets, hasLength(1));
    expect(wallets.single.note, 'Đã có sẵn');

    await db.close();
  });

  /// Schema v6: ví đã có cột note (thêm ở bước v5->v6) nhưng chưa có mục tiêu; danh mục
  /// chưa có cột cha. Phải khai đủ wallets_table ở đây — bước v7->v8 bên dưới đụng vào
  /// bảng này bất kể fixture đang kiểm bước nào, thiếu bảng là migration ném lỗi ngay.
  void createV6Database() {
    final db = sqlite3.open(file.path);

    db.execute('''
      CREATE TABLE wallets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        wallet_id TEXT NOT NULL UNIQUE,
        customer_id TEXT NULL,
        name TEXT NOT NULL,
        initial_balance INTEGER NOT NULL DEFAULT 0,
        currency TEXT NOT NULL DEFAULT 'VND',
        icon TEXT NULL,
        color TEXT NULL,
        wallet_type INTEGER NOT NULL DEFAULT 1,
        bank_name TEXT NULL,
        note TEXT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        exclude_from_total INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
      CREATE TABLE categories_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        category_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        icon TEXT NULL,
        color TEXT NULL,
        type INTEGER NOT NULL,
        group_name TEXT NULL,
        created_at INTEGER NOT NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
    ''');

    db.execute(
      "INSERT INTO wallets_table (wallet_id, name, initial_balance, created_at) "
      "VALUES ('w-1', 'Tiết kiệm', 30000000, 0)",
    );
    db.execute(
      "INSERT INTO categories_table (category_id, name, type, group_name, created_at) "
      "VALUES ('c-1', 'Ăn uống', 2, 'Thiết yếu', 0)",
    );

    db.execute('PRAGMA user_version = 6');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    db.dispose();
  }

  test('nâng v6 lên v7 thì danh mục có thêm cột cha, dữ liệu cũ giữ nguyên', () async {
    createV6Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final categories = await db.select(db.categoriesTable).get();

    expect(categories, hasLength(1));
    expect(categories.single.name, 'Ăn uống');
    expect(categories.single.parentCategoryId, isNull);

    await db.into(db.categoriesTable).insert(
          CategoriesTableCompanion.insert(
            categoryId: 'c-2',
            name: 'Ăn sáng',
            type: 2,
            parentCategoryId: const Value('c-1'),
            parentCategoryName: const Value('Ăn uống'),
            createdAt: Value(DateTime(2026, 1, 1)),
          ),
        );

    final child = await (db.select(db.categoriesTable)
          ..where((tbl) => tbl.categoryId.equals('c-2')))
        .getSingle();
    expect(child.parentCategoryId, 'c-1');
    expect(child.parentCategoryName, 'Ăn uống');

    await db.close();
  });

  /// Schema v7: danh mục đã có cột cha; ví chưa có số tiền/hạn mục tiêu.
  void createV7Database() {
    final db = sqlite3.open(file.path);

    db.execute('''
      CREATE TABLE wallets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        wallet_id TEXT NOT NULL UNIQUE,
        customer_id TEXT NULL,
        name TEXT NOT NULL,
        initial_balance INTEGER NOT NULL DEFAULT 0,
        currency TEXT NOT NULL DEFAULT 'VND',
        icon TEXT NULL,
        color TEXT NULL,
        wallet_type INTEGER NOT NULL DEFAULT 1,
        bank_name TEXT NULL,
        note TEXT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        exclude_from_total INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
      CREATE TABLE categories_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        category_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        icon TEXT NULL,
        color TEXT NULL,
        type INTEGER NOT NULL,
        group_name TEXT NULL,
        parent_category_id TEXT NULL,
        parent_category_name TEXT NULL,
        created_at INTEGER NOT NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
    ''');

    db.execute(
      "INSERT INTO wallets_table (wallet_id, name, initial_balance, created_at) "
      "VALUES ('w-1', 'Tiết kiệm', 30000000, 0)",
    );

    db.execute('PRAGMA user_version = 7');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    db.dispose();
  }

  test('nâng v7 lên v8 thì ví có thêm cột mục tiêu, dữ liệu cũ giữ nguyên', () async {
    createV7Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final wallets = await db.select(db.walletsTable).get();

    expect(wallets, hasLength(1));
    expect(wallets.single.name, 'Tiết kiệm');
    expect(wallets.single.targetAmount, isNull);
    expect(wallets.single.targetDate, isNull);

    await (db.update(db.walletsTable)..where((tbl) => tbl.walletId.equals('w-1'))).write(
      WalletsTableCompanion(
        targetAmount: Value(6000000000),
        targetDate: Value(DateTime(2027, 1, 1)),
      ),
    );

    final updated = await (db.select(db.walletsTable)
          ..where((tbl) => tbl.walletId.equals('w-1')))
        .getSingle();
    expect(updated.targetAmount, 6000000000);
    expect(updated.targetDate, DateTime(2027, 1, 1));

    await db.close();
  });

  /// Schema v8: ngân sách còn gắn với month/year, chưa có periodType/startDate/
  /// endDate/isRecurring.
  void createV8Database() {
    final db = sqlite3.open(file.path);

    db.execute('''
      CREATE TABLE budgets_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        budget_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        wallet_id TEXT NULL,
        category_id TEXT NULL,
        amount INTEGER NOT NULL,
        currency TEXT NOT NULL DEFAULT 'VND',
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
      CREATE TABLE categories_table (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        category_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        icon TEXT NULL,
        color TEXT NULL,
        type INTEGER NOT NULL,
        group_name TEXT NULL,
        parent_category_id TEXT NULL,
        parent_category_name TEXT NULL,
        created_at INTEGER NOT NULL,
        remote_updated_at INTEGER NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 1
      );
    ''');

    db.execute(
      "INSERT INTO budgets_table (budget_id, name, amount, month, year, created_at) "
      "VALUES ('b-1', 'Ăn uống', 400000000, 8, 2026, 0)",
    );

    db.execute('PRAGMA user_version = 8');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    db.dispose();
  }

  test(
    'nâng v8 lên v9 thì ngân sách bỏ month/year, thay bằng startDate/endDate cùng '
    'giá trị, dữ liệu cũ giữ nguyên',
    () async {
      createV8Database();

      final db = AppDatabase.forTesting(NativeDatabase(file));
      final budgets = await db.select(db.budgetsTable).get();

      expect(budgets, hasLength(1));
      final budget = budgets.single;
      expect(budget.name, 'Ăn uống');
      expect(Money.fromStorage(budget.amount), 4000000.0);

      // Ngân sách cũ nào cũng là kỳ tháng, StartDate là ngày 1 và EndDate là ngày cuối
      // của đúng (month=8, year=2026) đã lưu. So theo ngày lịch chứ không so nguyên
      // DateTime: Drift trả cột ngày giờ dưới dạng giờ địa phương của máy chạy test.
      expect(
        DateTime(budget.startDate.year, budget.startDate.month, budget.startDate.day),
        DateTime(2026, 8, 1),
      );
      expect(
        DateTime(budget.endDate.year, budget.endDate.month, budget.endDate.day),
        DateTime(2026, 8, 31),
      );
      expect(budget.periodType, 2); // BudgetPeriodType.month
      expect(budget.isRecurring, isFalse);

      await db.close();
    },
  );

  test('nâng từ v9 giữ nguyên danh mục đã có, coi là danh mục có sẵn đang hiện', () async {
    // Dựng bằng schema hiện tại rồi gỡ đúng hai cột v10 thêm vào.
    var db = AppDatabase.forTesting(NativeDatabase(file));
    await db.into(db.categoriesTable).insert(
          CategoriesTableCompanion.insert(categoryId: 'c-1', name: 'Ăn uống', type: 2),
        );
    await db.close();

    final raw = sqlite3.open(file.path)
      ..execute('ALTER TABLE categories_table DROP COLUMN is_system')
      ..execute('ALTER TABLE categories_table DROP COLUMN is_active')
      ..execute('PRAGMA user_version = 9');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    raw.dispose();

    db = AppDatabase.forTesting(NativeDatabase(file));
    final row = await db.select(db.categoriesTable).getSingle();

    expect(row.name, 'Ăn uống');
    expect(row.isSystem, isTrue);
    expect(row.isActive, isTrue);
    await db.close();
  });

  test('nâng từ v10 thêm bảng bản sao, giữ nguyên hàng đợi chưa gửi', () async {
    var db = AppDatabase.forTesting(NativeDatabase(file));
    await db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
          entityType: 'transaction', entityId: 't-1', actionType: 'create', payload: '{}'));
    await db.close();

    final raw = sqlite3.open(file.path)
      ..execute('DROP TABLE cached_records_table')
      ..execute('PRAGMA user_version = 10');
    // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
    raw.dispose();

    db = AppDatabase.forTesting(NativeDatabase(file));
    expect(await db.select(db.cachedRecordsTable).get(), isEmpty);
    expect((await db.select(db.syncQueue).getSingle()).entityId, 't-1');
    await db.close();
  });

  test('nâng từ v11 thêm các cột chia sẻ ví, ví và giao dịch cũ vẫn là của mình', () async {
    final current = AppDatabase.forTesting(NativeDatabase(file));
    await current.into(current.walletsTable).insert(
        WalletsTableCompanion.insert(walletId: 'w-1', name: 'Ví cũ'));
    await current.into(current.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 'tx-1',
          walletId: 'w-1',
          description: 'Ghi lúc mất mạng',
          amount: 5000,
          transactionType: 2,
          transactionDate: DateTime(2026, 12, 1),
        ));
    await current.close();

    sqlite3.open(file.path)
      ..execute('ALTER TABLE wallets_table DROP COLUMN share_permission')
      ..execute('ALTER TABLE wallets_table DROP COLUMN owner_name')
      ..execute('ALTER TABLE transactions_table DROP COLUMN created_by_name')
      ..execute('ALTER TABLE categories_table DROP COLUMN owner_id')
      ..execute('PRAGMA user_version = 11')
      // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
      ..dispose();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final wallet = await db.select(db.walletsTable).getSingle();
    final transaction = await db.select(db.transactionsTable).getSingle();

    expect(wallet.name, 'Ví cũ');
    expect(wallet.sharePermission, isNull);
    expect(transaction.description, 'Ghi lúc mất mạng');
    expect(transaction.createdByName, isNull);

    await db.close();
  });

  test('nâng từ v12 thêm tên người và hạn trả, giao dịch chưa gửi vẫn còn', () async {
    final current = AppDatabase.forTesting(NativeDatabase(file));
    await current.into(current.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 'tx-1',
          walletId: 'w-1',
          description: 'Cho vay lúc mất mạng',
          amount: 5000,
          transactionType: 6,
          transactionDate: DateTime(2026, 12, 1),
          isSynced: const Value(false),
        ));
    await current.close();

    sqlite3.open(file.path)
      ..execute('ALTER TABLE transactions_table DROP COLUMN counterparty')
      ..execute('ALTER TABLE transactions_table DROP COLUMN due_date')
      ..execute('PRAGMA user_version = 12')
      // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
      ..dispose();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final transaction = await db.select(db.transactionsTable).getSingle();

    expect(transaction.description, 'Cho vay lúc mất mạng');
    expect(transaction.isSynced, isFalse);
    expect(transaction.counterparty, isNull);
    expect(transaction.dueDate, isNull);
    await db.close();
  });

  test('nâng từ v13: giao dịch cũ vẫn tính vào báo cáo và chưa thuộc sự kiện nào', () async {
    final current = AppDatabase.forTesting(NativeDatabase(file));
    await current.into(current.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 'tx-1',
          walletId: 'w-1',
          description: 'Ghi lúc mất mạng',
          amount: 5000,
          transactionType: 2,
          transactionDate: DateTime(2026, 12, 1),
          isSynced: const Value(false),
        ));
    await current.close();

    sqlite3.open(file.path)
      ..execute('ALTER TABLE transactions_table DROP COLUMN exclude_from_report')
      ..execute('ALTER TABLE transactions_table DROP COLUMN event_id')
      ..execute('PRAGMA user_version = 13')
      // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
      ..dispose();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final transaction = await db.select(db.transactionsTable).getSingle();

    expect(transaction.description, 'Ghi lúc mất mạng');
    expect(transaction.isSynced, isFalse);
    expect(transaction.excludeFromReport, isFalse);
    expect(transaction.eventId, isNull);
    await db.close();
  });

  test('nâng từ v14: ví tạo lúc mất mạng còn nguyên và vẫn dùng mọi danh mục', () async {
    final current = AppDatabase.forTesting(NativeDatabase(file));
    await current.into(current.walletsTable).insert(WalletsTableCompanion.insert(
          walletId: 'w-1',
          name: 'Ví tạo lúc mất mạng',
          initialBalance: const Value(5000),
          isSynced: const Value(false),
        ));
    await current.close();

    final raw = sqlite3.open(file.path);
    for (final column in [
      'credit_limit', 'statement_day', 'payment_due_day', 'sort_order', 'hidden_category_ids', //
    ]) {
      raw.execute('ALTER TABLE wallets_table DROP COLUMN $column');
    }
    raw
      ..execute('PRAGMA user_version = 14')
      // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
      ..dispose();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final wallet = await db.select(db.walletsTable).getSingle();

    expect(wallet.name, 'Ví tạo lúc mất mạng');
    expect(wallet.initialBalance, 5000);
    expect(wallet.isSynced, isFalse);
    expect(wallet.creditLimit, isNull);
    expect(wallet.sortOrder, isNull);
    expect(wallet.hiddenCategoryIds, isEmpty);
    await db.close();
  });

  test('nâng từ v15: giao dịch ghi lúc mất mạng còn nguyên và đính kèm được ảnh', () async {
    final current = AppDatabase.forTesting(NativeDatabase(file));
    await current.into(current.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 'tx-1',
          walletId: 'w-1',
          description: 'Ghi lúc mất mạng',
          amount: 5000,
          transactionType: 2,
          transactionDate: DateTime(2026, 12, 1),
          isSynced: const Value(false),
        ));
    await current.close();

    sqlite3.open(file.path)
      ..execute('ALTER TABLE transactions_table DROP COLUMN photo_ids')
      ..execute('DROP TABLE photos_table')
      ..execute('PRAGMA user_version = 15')
      // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
      ..dispose();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final transaction = await db.select(db.transactionsTable).getSingle();
    expect(transaction.description, 'Ghi lúc mất mạng');
    expect(transaction.isSynced, isFalse);
    expect(transaction.photoIds, isEmpty);
    expect(await db.select(db.photosTable).get(), isEmpty);
    await db.close();
  });

  test('nâng từ v16: ngân sách tạo lúc mất mạng còn nguyên', () async {
    final current = AppDatabase.forTesting(NativeDatabase(file));
    await current.into(current.budgetsTable).insert(BudgetsTableCompanion.insert(
          budgetId: 'b-1',
          name: 'Ăn uống',
          categoryId: const Value('an'),
          amount: 5000,
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 31),
          isSynced: const Value(false),
        ));
    await current.close();

    sqlite3.open(file.path)
      ..execute('ALTER TABLE budgets_table DROP COLUMN extra_category_ids')
      ..execute('ALTER TABLE budgets_table DROP COLUMN is_remaining')
      ..execute('PRAGMA user_version = 16')
      // ignore: deprecated_member_use — bản sqlite3 đang dùng chưa có close().
      ..dispose();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    final budget = await db.select(db.budgetsTable).getSingle();
    expect((budget.categoryId, budget.amount, budget.isSynced), ('an', 5000, false));
    expect(budget.extraCategoryIds, isEmpty);
    expect(budget.isRemaining, isFalse);
    await db.close();
  });
}
