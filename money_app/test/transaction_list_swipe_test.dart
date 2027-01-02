import 'dart:async';

import 'package:flutter/material.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/core/widgets/app_icon_tile.dart';
import 'package:money_app/core/widgets/picker_pill.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/preferences/last_wallet_store.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/overview_display_mode_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/transaction/presentation/pages/transaction_list_page.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';

/// Mỗi kỳ trả về một con số chi khác nhau, để nhìn vào màn hình là biết đang hiển thị
/// dữ liệu của kỳ nào.
class _FakeTransactionRepository implements TransactionRepository {
  /// Số tiền chi theo tháng của mốc bắt đầu; tháng nào không khai thì coi như rỗng.
  static const _expenseByMonth = {8: 111000.0, 7: 222000.0, 6: 333000.0};

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async {
    final amount = _expenseByMonth[startDate?.month] ?? 999000.0;

    return [
      Transaction(
        id: 'tx-${startDate?.month}',
        walletId: 'w1',
        description: 'Chi tháng ${startDate?.month}',
        amount: amount,
        type: TransactionType.expense,
        transactionDate: startDate ?? DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
      ),
    ];
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return TransactionTotals(
      expense: _expenseByMonth[startDate?.month] ?? 999000.0,
      count: 1,
    );
  }

  @override
  Future<Transaction> getTransaction(String id) => throw UnimplementedError();
  @override
  Future<Transaction> createTransaction(CreateTransactionRequest request) =>
      throw UnimplementedError();
  @override
  Future<List<Transaction>> createTransfer(CreateTransferRequest request) => throw UnimplementedError();
  @override
  Future<Transaction> updateTransaction(String id, UpdateTransactionRequest request) =>
      throw UnimplementedError();
  @override
  Future<void> deleteTransaction(String id) => throw UnimplementedError();
}

class _FakeWalletRepository implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => const [
        Wallet(id: 'w1', customerId: 'c1', name: 'Ví chính', balance: 1000000),
      ];

  @override
  Future<Wallet> createWallet(CreateWalletRequest request) => throw UnimplementedError();
  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) =>
      throw UnimplementedError();
  @override
  Future<void> deleteWallet(String id) => throw UnimplementedError();
}

/// Ví thứ hai chỉ hiện ra sau lượt đồng bộ kế tiếp.
class _GrowingWalletRepository extends _FakeWalletRepository {
  bool synced = false;

  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => [
        ...await super.getWallets(),
        if (synced) const Wallet(id: 'w2', customerId: 'c1', name: 'Ví về sau', balance: 5),
      ];
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sl.registerLazySingleton<LastWalletStore>(
      () => LastWalletStore(sl<SharedPreferences>()),
    );
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();

    final baseDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(baseDb.close);

    // Số tab tháng cắt theo giao dịch cũ nhất; không có gì cũ thì chỉ còn ba kỳ và
    // không vuốt lùi được.
    await baseDb.into(baseDb.transactionsTable).insert(
          TransactionsTableCompanion.insert(
            transactionId: 'tx-cu-nhat',
            walletId: 'w1',
            description: 'Giao dịch cũ',
            amount: 1000,
            transactionType: 2,
            transactionDate: DateTime.now().subtract(const Duration(days: 200)),
          ),
        );
    sl.registerLazySingleton<FinanceService>(
      () => FinanceService(FinanceLocalDataSourceImpl(baseDb), baseDb),
    );
    sl.registerFactory<TransactionCubit>(
        () => TransactionCubit(_FakeTransactionRepository()));
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<OverviewDisplayModeCubit>(OverviewDisplayModeCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));
  });

  tearDown(() => sl.reset());

  testWidgets('trang kề hiện số liệu của chính nó ngay giữa cú vuốt', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    // Mở màn là ở "Tháng này". Tính theo đồng hồ: viết cứng tháng 8 thì test chỉ đúng
    // trong đúng tháng nó được viết.
    final now = DateTime.now();
    final thisMonth = 'Chi tháng ${now.month}';
    final lastMonth = 'Chi tháng ${DateTime(now.year, now.month - 1).month}';
    expect(find.text(thisMonth), findsOneWidget,
        reason: 'kỳ đang xem phải hiện giao dịch của chính nó');

    // Nạp trước hai kỳ kề đã chạy sau khi kỳ hiện tại xong.
    await tester.pumpAndSettle();

    // Kéo sang phải = lùi về tháng trước, nhưng chưa thả tay: cả hai trang cùng ở trên
    // màn hình, đúng khoảnh khắc trước đây cả ba trang hiện chung một bộ số liệu.
    final gesture = await tester.startGesture(const Offset(210, 600));
    await gesture.moveBy(const Offset(300, 0));
    await tester.pump();

    // Ngay lúc này cả hai trang cùng nằm trên màn hình, mỗi trang phải là số của nó.
    expect(find.text(lastMonth), findsOneWidget,
        reason: 'trang kề phải hiện giao dịch của tháng trước ngay giữa cú vuốt');
    expect(find.text(thisMonth), findsOneWidget,
        reason: 'trang đang xem vẫn giữ giao dịch của nó');

    await gesture.up();
    await tester.pumpAndSettle();

    // Thả tay xong thì đã đứng hẳn ở tháng trước.
    expect(find.text(lastMonth), findsOneWidget);
    expect(find.text(thisMonth), findsNothing);
  });

  testWidgets('thanh kỳ sáng sang tab mới ngay giữa cú vuốt, chưa cần thả tay',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tháng này'), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(210, 600));
    await gesture.moveBy(const Offset(300, 0));
    await tester.pump();

    // Trước đây phải thả tay xong thanh kỳ mới đổi.
    expect(find.text('Tháng trước'), findsOneWidget,
        reason: 'thanh kỳ phải đổi ngay khi vuốt qua nửa đường');

    await gesture.up();
    await tester.pumpAndSettle();
  });

  /// Giao dịch vừa lưu phải hiện ngay ở kỳ "Tháng này".
  ///
  /// Màn hình cắt mốc "bây giờ" xuống đầu phút để cache của cubit ổn định. Nếu ranh
  /// giới đặt ở đầu phút thì giao dịch lưu lúc 14:23:45 nằm sau mốc 14:23:00 và bị xếp
  /// vào tab Tương lai — lưu xong không thấy đâu, phải tải lại mới hiện.
  ///
  /// Test này chạy màn hình thật trên SQLite thật nên kiểm đúng `_rangeOf`, không phải
  /// một bản sao logic.
  testWidgets('giao dịch vừa lưu xong hiện ngay, không cần tải lại', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
          walletId: 'w-1',
          name: 'Tiền mặt',
          initialBalance: Value(Money.toStorage(1000000)),
        ));

    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);
    final repository = TransactionRepositoryImpl(
      remoteDataSource: _OfflineRemote(),
      localDataSource: TransactionLocalDataSourceImpl(db),
      financeService: finance,
      outbox: SyncDao(db),
    );

    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerLazySingleton<LastWalletStore>(
      () => LastWalletStore(sl<SharedPreferences>()),
    );
    sl.registerLazySingleton<FinanceService>(() => finance);
    sl.registerFactory<TransactionCubit>(
      () => TransactionCubit(repository, localChanges: finance.watchChanges()),
    );
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<OverviewDisplayModeCubit>(OverviewDisplayModeCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));

    // Đúng thứ repository ghi ra khi người dùng bấm Lưu: thời điểm hiện tại, có cả giây.
    await repository.createTransaction(CreateTransactionRequest(
      walletId: 'w-1',
      categoryId: 'c-1',
      description: 'Vừa mới lưu',
      amount: 50000.0,
      transactionType: 2,
      transactionDate: DateTime.now(),
    ));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Vừa mới lưu'), findsOneWidget,
        reason: 'giao dịch của phút hiện tại phải nằm trong kỳ Tháng này');
  });

  /// Dòng chính là tên danh mục, ghi chú xuống dòng nhỏ bên dưới — không lặp lại một
  /// câu ở cả hai dòng như trước.
  testWidgets('dòng giao dịch hiện tên ở trên, ghi chú ở dưới', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
          walletId: 'w-1',
          name: 'Tiền mặt',
          initialBalance: Value(Money.toStorage(1000000)),
        ));
    await db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 'tx-1',
          walletId: 'w-1',
          description: 'Hoá đơn & Tiện ích',
          amount: Money.toStorage(55000),
          transactionType: 2,
          transactionDate: DateTime.now(),
          note: const Value('Youtube ngày 19'),
        ));

    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);

    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerLazySingleton<LastWalletStore>(
      () => LastWalletStore(sl<SharedPreferences>()),
    );
    sl.registerLazySingleton<FinanceService>(() => finance);
    sl.registerFactory<TransactionCubit>(
      () => TransactionCubit(TransactionRepositoryImpl(
        remoteDataSource: _OfflineRemote(),
        localDataSource: TransactionLocalDataSourceImpl(db),
        financeService: finance,
        outbox: SyncDao(db),
      )),
    );
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<OverviewDisplayModeCubit>(OverviewDisplayModeCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Hoá đơn & Tiện ích'), findsOneWidget);
    expect(find.text('Youtube ngày 19 • Tiền mặt'), findsOneWidget);
  });

  /// Mở sổ giao dịch phải quay lại đúng ví lần trước đang xem, không nhảy về
  /// "Tất cả ví" — phần lớn người dùng chỉ theo dõi một ví chính.
  testWidgets('mở lại đúng ví đã chọn lần trước', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await sl.reset();
    SharedPreferences.setMockInitialValues({'last_selected_wallet_id': 'w1'});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerLazySingleton<LastWalletStore>(
      () => LastWalletStore(sl<SharedPreferences>()),
    );
    final emptyDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(emptyDb.close);
    sl.registerLazySingleton<FinanceService>(
      () => FinanceService(FinanceLocalDataSourceImpl(emptyDb), emptyDb),
    );
    sl.registerFactory<TransactionCubit>(
      () => TransactionCubit(_FakeTransactionRepository()),
    );
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<OverviewDisplayModeCubit>(OverviewDisplayModeCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Ví chính'), findsOneWidget);
    expect(find.text('Tất cả ví'), findsNothing);
    // Ô chọn ví phải mang hình của đúng ví đó, không phải hình ví chung.
    expect(
      find.descendant(of: find.byType(PickerPill), matching: find.byType(WalletIconTile)),
      findsOneWidget,
    );
  });

  /// Ví nhớ từ lần trước có thể đã bị xoá, hoặc thuộc tài khoản khác vừa đăng nhập.
  /// Không đối chiếu thì màn hình lọc theo một ví không tồn tại và rỗng mãi mãi.
  testWidgets('ví đã nhớ chưa có trong máy thì tạm hiện tất cả ví, có rồi thì quay lại', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await sl.reset();
    SharedPreferences.setMockInitialValues({'last_selected_wallet_id': 'w2'});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerLazySingleton<LastWalletStore>(
      () => LastWalletStore(sl<SharedPreferences>()),
    );
    final emptyDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(emptyDb.close);
    sl.registerLazySingleton<FinanceService>(
      () => FinanceService(FinanceLocalDataSourceImpl(emptyDb), emptyDb),
    );
    sl.registerFactory<TransactionCubit>(
      () => TransactionCubit(_FakeTransactionRepository()),
    );
    final repository = _GrowingWalletRepository();
    final changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    sl.registerFactory<WalletCubit>(
      () => WalletCubit(repository, localChanges: changes.stream),
    );
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<OverviewDisplayModeCubit>(OverviewDisplayModeCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tất cả ví'), findsOneWidget);
    expect(sl<LastWalletStore>().read(), 'w2', reason: 'app không tự quên ví người dùng chọn');

    repository.synced = true;
    changes.add(null);
    await tester.pumpAndSettle();

    expect(find.text('Tất cả ví'), findsNothing);
    expect(find.text('Ví về sau'), findsWidgets);
  });

  /// Số tab tháng cắt theo giao dịch cũ nhất. Dựng sẵn ba năm rồi để người dùng vuốt
  /// qua hàng chục tab trống là vô nghĩa.
  Future<void> pumpWithEarliest(WidgetTester tester, DateTime? earliest) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await db.into(db.walletsTable).insert(
          WalletsTableCompanion.insert(walletId: 'w1', name: 'Ví chính'),
        );

    if (earliest != null) {
      await db.into(db.transactionsTable).insert(
            TransactionsTableCompanion.insert(
              transactionId: 'tx-cu',
              walletId: 'w1',
              description: 'Giao dịch cũ nhất',
              amount: 1000,
              transactionType: 2,
              transactionDate: earliest,
            ),
          );
    }

    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);

    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerLazySingleton<LastWalletStore>(
      () => LastWalletStore(sl<SharedPreferences>()),
    );
    sl.registerLazySingleton<FinanceService>(() => finance);
    sl.registerFactory<TransactionCubit>(
      () => TransactionCubit(TransactionRepositoryImpl(
        remoteDataSource: _OfflineRemote(),
        localDataSource: TransactionLocalDataSourceImpl(db),
        financeService: finance,
        outbox: SyncDao(db),
      )),
    );
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<OverviewDisplayModeCubit>(OverviewDisplayModeCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('không có giao dịch nào thì chỉ còn ba kỳ, không vuốt lùi được',
      (tester) async {
    await pumpWithEarliest(tester, null);

    expect(find.byType(TabBarView), findsOneWidget);
    expect(tester.widget<TabBarView>(find.byType(TabBarView)).children, hasLength(3));
  });

  testWidgets('dữ liệu bắt đầu từ ba tháng trước thì chỉ có ngần ấy tab',
      (tester) async {
    final now = DateTime.now();
    await pumpWithEarliest(tester, DateTime(now.year, now.month - 3, 15));

    // 3 tháng lùi + kỳ "Tháng này" + kỳ "Tương lai".
    expect(tester.widget<TabBarView>(find.byType(TabBarView)).children, hasLength(5));
  });

  testWidgets('dữ liệu chỉ trong tháng này vẫn giữ tối thiểu ba kỳ', (tester) async {
    await pumpWithEarliest(tester, DateTime.now());

    expect(tester.widget<TabBarView>(find.byType(TabBarView)).children, hasLength(3));
  });

  /// Kỳ đã qua xếp mới nhất lên đầu; kỳ tương lai thì ngược lại — khoản sắp phải trả
  /// trước, khoản còn xa xuống dưới.
  testWidgets('tab Tương lai xếp từ gần tới xa', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await db.into(db.walletsTable).insert(
          WalletsTableCompanion.insert(walletId: 'w1', name: 'Ví chính'),
        );

    final now = DateTime.now();
    for (final (days, name) in [(3, 'Gần nhất'), (10, 'Giữa'), (25, 'Xa nhất')]) {
      await db.into(db.transactionsTable).insert(
            TransactionsTableCompanion.insert(
              transactionId: 'tx-$days',
              walletId: 'w1',
              description: name,
              amount: 1000,
              transactionType: 2,
              transactionDate: now.add(Duration(days: days)),
            ),
          );
    }

    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);

    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerLazySingleton<LastWalletStore>(
      () => LastWalletStore(sl<SharedPreferences>()),
    );
    sl.registerLazySingleton<FinanceService>(() => finance);
    sl.registerFactory<TransactionCubit>(
      () => TransactionCubit(TransactionRepositoryImpl(
        remoteDataSource: _OfflineRemote(),
        localDataSource: TransactionLocalDataSourceImpl(db),
        financeService: finance,
        outbox: SyncDao(db),
      )),
    );
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<OverviewDisplayModeCubit>(OverviewDisplayModeCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kỳ sau'));
    await tester.pumpAndSettle();

    double topOf(String name) => tester.getTopLeft(find.text(name)).dy;

    expect(topOf('Gần nhất'), lessThan(topOf('Giữa')));
    expect(topOf('Giữa'), lessThan(topOf('Xa nhất')));
  });

  testWidgets('phần đầu có đủ viên thuốc ví, số dư, thanh kỳ và khối tổng', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tất cả ví'), findsOneWidget);
    expect(find.text('Số dư'), findsOneWidget);

    expect(find.text('Tháng này'), findsOneWidget);
    expect(find.byTooltip('Kỳ trước'), findsOneWidget);

    // Bấm tên kỳ thì chọn thẳng được kỳ khác.
    await tester.tap(find.text('Tháng này'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tương lai'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn kỳ'), findsNothing);
    expect(find.text('Tương lai'), findsOneWidget);

    expect(find.text('Tiền vào'), findsOneWidget);
    expect(find.text('Tiền ra'), findsOneWidget);
  });

  /// Phần tổng từng đứng yên, chiếm nửa màn hình nên đọc sổ chỉ thấy vài dòng.
  testWidgets('cuộn sổ thì số dư và khối tổng trôi theo, thanh kỳ ở lại', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 340));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();

    double topOf(String text) => tester.getTopLeft(find.text(text)).dy;
    final balance = topOf('Số dư');
    final period = topOf('Tháng này');
    final income = topOf('Tiền vào');
    expect(balance, lessThan(period));
    expect(period, lessThan(income));

    // Đặt tay lên chính số dư mà kéo: cả hai cùng trôi đúng một quãng như nhau.
    await tester.dragFrom(Offset(200, balance + 5), const Offset(0, -50));
    await tester.pumpAndSettle();
    final moved = income - topOf('Tiền vào');
    expect(moved, greaterThan(20));
    expect(balance - topOf('Số dư'), moreOrLessEquals(moved, epsilon: 0.5));

    await tester.dragFrom(const Offset(200, 300), const Offset(0, -600));
    await tester.pumpAndSettle();
    final pinned = topOf('Tháng này');
    expect(pinned, greaterThan(balance - 20));
    expect(pinned, lessThan(period));

    // Sang kỳ khác thì trang mới bắt đầu từ đầu, số dư hiện lại đúng chỗ cũ.
    await tester.tap(find.byTooltip('Kỳ trước'));
    await tester.pumpAndSettle();
    expect(topOf('Số dư'), moreOrLessEquals(balance, epsilon: 0.5));
    expect(topOf('Tiền vào'), moreOrLessEquals(income, epsilon: 0.5));
  });
}

/// Mạng hỏng — buộc màn hình đọc từ SQLite, đúng như lúc vừa ghi xong tại máy.
class _OfflineRemote implements TransactionRemoteDataSource {
  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  }) async =>
      throw Exception('Không có mạng');
  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async =>
      throw Exception('Không có mạng');
  @override
  Future<Transaction> getTransaction(String id) async => throw Exception('offline');
  @override
  Future<Transaction> createTransaction(CreateTransactionRequest request) async =>
      throw Exception('offline');
  @override
  Future<List<Transaction>> createTransfer(CreateTransferRequest request) async =>
      throw Exception('offline');
  @override
  Future<Transaction> updateTransaction(String id, UpdateTransactionRequest request) async =>
      throw Exception('offline');
  @override
  Future<void> deleteTransaction(String id) async {}
}
