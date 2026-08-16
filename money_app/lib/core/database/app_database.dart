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
  @override
  int get schemaVersion => 2;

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
      },
    );
  }
}

// ========== TABLE DEFINITIONS ==========

/// Transactions table
class TransactionsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get transactionId => text().unique()();
  TextColumn get walletId => text()();

  /// Null với hai vế chuyển tiền.
  TextColumn get categoryId => text().nullable()();
  TextColumn get description => text()();
  RealColumn get amount => real()();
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
class WalletsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get walletId => text().unique()();
  TextColumn get customerId => text().nullable()();
  TextColumn get name => text()();
  RealColumn get balance => real().withDefault(const Constant(0))();

  /// Số dư ban đầu khi tạo ví; số dư hiện tại do server tính.
  RealColumn get initialBalance => real().withDefault(const Constant(0))();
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
class CategoriesTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get categoryId => text()();
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  IntColumn get type => integer()(); // 1 = income, 2 = expense, 3 = both
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Budgets table
class BudgetsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get budgetId => text()();

  /// Null = ngân sách áp dụng cho mọi ví.
  TextColumn get walletId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  RealColumn get amount => real()();
  TextColumn get period => text()(); // monthly, weekly, yearly
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
