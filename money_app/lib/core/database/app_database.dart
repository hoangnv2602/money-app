import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import 'tables/sync_tables.dart';

part 'app_database.g.dart';

/// Main application database using Drift
@DriftDatabase(tables: [
  TransactionsTable,
  WalletsTable,
  CategoriesTable,
  BooksTable,
  BudgetsTable,
  SyncQueue,
  SyncHistory,
  SyncMetadata,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // For testing
  AppDatabase.forTesting(super.e);

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle migrations
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(join(dbFolder.path, 'money_app.db'));
    return NativeDatabase.createInBackground(file);
  });
}

// ========== TABLE DEFINITIONS ==========

/// Transactions table
class TransactionsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get transactionId => text().unique()();
  TextColumn get bookId => text()();
  TextColumn get walletId => text().nullable()();
  TextColumn get categoryId => text()();
  TextColumn get description => text()();
  RealColumn get amount => real()();
  IntColumn get transactionType => integer()(); // 1 = income, 2 = expense
  DateTimeColumn get transactionDate => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get color => text().nullable()();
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
  TextColumn get bookId => text().nullable()();
  TextColumn get customerId => text().nullable()();
  TextColumn get name => text()();
  RealColumn get balance => real().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('VND'))();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  IntColumn get walletType => integer().withDefault(const Constant(1))();
  TextColumn get bankName => text().nullable()();
  RealColumn get goalAmount => real().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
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

/// Books table
class BooksTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get bookId => text()();
  TextColumn get name => text()();
  TextColumn get currency => text().withDefault(const Constant('VND'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Budgets table
class BudgetsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get budgetId => text()();
  TextColumn get bookId => text()();
  TextColumn get categoryId => text()();
  RealColumn get amount => real()();
  TextColumn get period => text()(); // monthly, weekly, yearly
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
