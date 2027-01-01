import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:money_app/core/theme/app_theme.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/entities/category_group.dart';
import 'package:money_app/features/category/domain/requests/create_category_request.dart';
import 'package:money_app/features/category/domain/requests/update_category_request.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/transaction/presentation/pages/transaction_detail_page.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';
import 'support/no_photos.dart';

class _OfflineRemote implements TransactionRemoteDataSource {
  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  }) async =>
      const [];
  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async =>
      const TransactionTotals();
  @override
  Future<Transaction> getTransaction(String id) async => throw UnimplementedError();
  @override
  Future<Transaction> createTransaction(CreateTransactionRequest request) async =>
      throw UnimplementedError();
  @override
  Future<List<Transaction>> createTransfer(CreateTransferRequest request) async =>
      throw UnimplementedError();
  @override
  Future<Transaction> updateTransaction(String id, UpdateTransactionRequest request) async =>
      throw UnimplementedError();
  @override
  Future<void> deleteTransaction(String id) async {}
}

class _FakeWalletRepository implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async =>
      const [Wallet(id: 'w-1', customerId: 'c1', name: 'Tiền mặt', balance: 1000000)];
  @override
  Future<Wallet> createWallet(CreateWalletRequest request) => throw UnimplementedError();
  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) =>
      throw UnimplementedError();
  @override
  Future<void> deleteWallet(String id) => throw UnimplementedError();
}

class _FakeCategoryRepository implements CategoryRepository {
  @override
  Future<void> mergeCategory(String id, String targetId) => throw UnimplementedError();

  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async => const [
        Category(id: 'c-1', name: 'Cà phê', icon: 'coffee', color: '#A855F7', type: 2),
      ];
  @override
  Future<List<CategoryGroup>> getCategoryGroups() async => throw UnimplementedError();
  @override
  Future<Category> createCategory(CreateCategoryRequest request) async => throw UnimplementedError();
  @override
  Future<Category> updateCategory(String id, UpdateCategoryRequest request) async =>
      throw UnimplementedError();
  @override
  Future<void> deleteCategory(String id) => throw UnimplementedError();
}

void main() {
  late AppDatabase db;
  late SyncDao dao;

  final transaction = Transaction(
    id: 'tx-1',
    walletId: 'w-1',
    walletName: 'Tiền mặt',
    categoryId: 'c-1',
    categoryName: 'Cà phê',
    description: 'Cà phê',
    amount: 25000,
    type: TransactionType.expense,
    transactionDate: DateTime(2026, 7, 31),
    note: 'Cà phê với khách',
    createdAt: DateTime(2026, 7, 31),
  );

  setUpAll(() => initializeDateFormatting('vi'));

  setUp(() async {
    registerNoPhotos();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = SyncDao(db);

    final local = TransactionLocalDataSourceImpl(db);
    await local.saveTransaction(transaction);
    await db.into(db.walletsTable).insert(
        WalletsTableCompanion.insert(walletId: 'w-1', name: 'Tiền mặt'));
    sl.registerSingleton<FinanceService>(FinanceService(FinanceLocalDataSourceImpl(db), db));

    final repository = TransactionRepositoryImpl(
      remoteDataSource: _OfflineRemote(),
      localDataSource: local,
      financeService: FinanceService(FinanceLocalDataSourceImpl(db), db),
      outbox: dao,
    );

    sl.registerLazySingleton<TransactionRepository>(() => repository);
    sl.registerLazySingleton<TransactionCubit>(() => TransactionCubit(repository));
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
    sl.registerLazySingleton<CategoryRepository>(() => _FakeCategoryRepository());

    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));
  });

  tearDown(() async {
    await sl.reset();
    await db.close();
  });

  Future<void> pumpDetail(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      // Dòng ngày hiện "... tháng 7 2026" bằng tiếng Việt; không khai rõ locale thì môi
      // trường test mặc định 'en' và bài kiểm bên dưới không khớp được.
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: TransactionDetailPage(transaction: transaction),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('hiện đủ thông tin của giao dịch', (tester) async {
    await pumpDetail(tester);

    expect(find.text('Cà phê'), findsOneWidget);
    expect(find.text('-25.000 đ'), findsOneWidget);
    expect(find.text('Tiền mặt'), findsOneWidget);
    expect(find.text('Cà phê với khách'), findsOneWidget);
    expect(find.textContaining('tháng 7 2026'), findsOneWidget);
  });

  testWidgets('trả nợ là tiền ra: dấu trừ, màu đỏ', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: TransactionDetailPage(
        transaction: Transaction(
          id: 'tx-3',
          walletId: 'w-1',
          description: 'Trả nợ',
          amount: 1000000,
          type: TransactionType.debtOut,
          transactionDate: DateTime(2026, 8, 3),
          createdAt: DateTime(2026, 8, 3),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.text('-1.000.000 đ')).style?.color, AppTheme.errorColor);
  });

  testWidgets('có đủ ba hành động: Sửa, Sao chép, Xoá', (tester) async {
    await pumpDetail(tester);

    expect(find.text('Sửa'), findsOneWidget);
    expect(find.text('Sao chép'), findsOneWidget);
    expect(find.text('Xoá giao dịch'), findsOneWidget);
  });

  testWidgets('sao chép: lùi một ngày, lưu, rồi xem khoản vừa ghi', (tester) async {
    sl.registerSingleton<WalletRepository>(_FakeWalletRepository());
    await pumpDetail(tester);

    await tester.tap(find.text('Sao chép'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ngày trước'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sao chép'));
    await tester.pumpAndSettle();

    expect(find.text('Đã sao chép giao dịch'), findsOneWidget);
    final rows = await db.select(db.transactionsTable).get();
    expect(rows, hasLength(2));
    final copy = rows.singleWhere((row) => row.transactionId != 'tx-1');
    final original = rows.singleWhere((row) => row.transactionId == 'tx-1');
    expect(DateUtils.isSameDay(copy.transactionDate, DateUtils.addDaysToDate(DateTime.now(), -1)), isTrue);
    expect((copy.amount, copy.categoryId, copy.walletId, copy.note),
        (original.amount, original.categoryId, original.walletId, original.note));

    await tester.tap(find.text('Xem'));
    await tester.pumpAndSettle();
    expect(find.text('Cà phê với khách'), findsOneWidget);
  });

  testWidgets('bấm Xoá phải hỏi lại trước, huỷ thì không xoá gì', (tester) async {
    await pumpDetail(tester);

    await tester.tap(find.text('Xoá giao dịch'));
    await tester.pumpAndSettle();

    expect(find.text('Huỷ'), findsOneWidget);
    expect(find.textContaining('Số dư ví sẽ được tính lại'), findsOneWidget);

    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();

    expect(await db.select(db.transactionsTable).get(), hasLength(1),
        reason: 'bấm huỷ thì giao dịch phải còn nguyên');
  });

  testWidgets('xác nhận xoá thì bản ghi biến mất và được xếp hàng gửi lên', (tester) async {
    await pumpDetail(tester);

    await tester.tap(find.text('Xoá giao dịch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá'));
    await tester.pumpAndSettle();

    expect(await db.select(db.transactionsTable).get(), isEmpty);

    final pending = await dao.getPendingItems();
    expect(pending.single.actionType, SyncActionType.delete);
    expect(pending.single.entityId, 'tx-1');
  });

  testWidgets('bấm Sửa mở màn hình sửa với dữ liệu điền sẵn', (tester) async {
    await pumpDetail(tester);

    await tester.tap(find.text('Sửa'));
    await tester.pumpAndSettle();

    expect(find.text('Sửa giao dịch'), findsOneWidget);
    expect(find.text('25.000'), findsWidgets, reason: 'số tiền cũ điền sẵn');
    expect(find.text('Cà phê với khách'), findsWidgets, reason: 'ghi chú cũ điền sẵn');
  });

  testWidgets('chuyển tiền không cho sửa và cảnh báo xoá cả hai vế', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final transfer = Transaction(
      id: 'tx-2',
      walletId: 'w-1',
      description: 'Chuyển tiền đi',
      amount: 3000000,
      type: TransactionType.transferOut,
      transferGroupId: 'g-1',
      transactionDate: DateTime(2026, 8, 3),
      createdAt: DateTime(2026, 8, 3),
    );

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: TransactionDetailPage(transaction: transfer),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Sửa'), findsNothing,
        reason: 'sửa một vế là hai ví lệch nhau');
    expect(find.text('Sao chép'), findsNothing);

    await tester.tap(find.text('Xoá giao dịch'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cả hai vế ở hai ví đều bị xoá'), findsOneWidget);
  });

  /// Nạp lại phải xong **trước** khi màn chi tiết đóng. Ngược lại, người dùng quay ra
  /// tới nơi rồi mới thấy dòng vừa xoá biến mất — trông như màn hình giật một nhịp.
  testWidgets('nạp lại xong mới đóng màn chi tiết', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final order = <String>[];

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute(
          builder: (_) => TransactionDetailPage(
            transaction: transaction,
            onChanged: () async {
              await Future<void>.delayed(const Duration(milliseconds: 50));
              order.add('nạp lại');
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xoá giao dịch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá'));

    // Trong lúc chờ, nút phải khoá lại và hiện vòng quay để người dùng biết đang bận.
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    order.add('đóng màn hình');

    expect(order, ['nạp lại', 'đóng màn hình']);
  });

  testWidgets('xoá hỏng thì mở khoá lại nút, không đóng màn hình', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: TransactionDetailPage(
        transaction: transaction,
        onChanged: () async => throw Exception('mạng hỏng'),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xoá giao dịch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionDetailPage), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing,
        reason: 'hỏng rồi thì đừng để nút quay mãi');
  });

  /// Sửa ngày rồi lưu: dữ liệu trong máy phải mang ngày mới, và màn hình phía sau
  /// phải được nạp lại.
  testWidgets('sửa ngày xong thì ngày mới được lưu và báo cho màn hình sau', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    var reloaded = false;

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: TransactionDetailPage(
        transaction: transaction,
        onChanged: () async => reloaded = true,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sửa'));
    await tester.pumpAndSettle();

    // Lùi một ngày bằng nút mũi tên.
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    final row = await db.select(db.transactionsTable).getSingle();
    expect(row.transactionDate.day, 30, reason: 'từ 31/7 lùi một ngày còn 30/7');
    expect(reloaded, isTrue, reason: 'màn hình phía sau phải được nạp lại');
  });
}
