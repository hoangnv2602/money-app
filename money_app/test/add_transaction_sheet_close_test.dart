import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:money_app/features/category/domain/services/category_sort.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/core/widgets/note_editor_page.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/entities/category_group.dart';
import 'package:money_app/features/category/domain/requests/create_category_request.dart';
import 'package:money_app/features/category/domain/requests/update_category_request.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/transaction/presentation/pages/add_transaction_page.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';
import 'support/no_photos.dart';

class _EmptyRemote implements TransactionRemoteDataSource {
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
        Category(id: 'c-1', name: 'Ăn uống', icon: 'restaurant', color: '#FF6B6B', type: 2),
        Category(id: 'c-2', name: 'Cho vay', icon: 'lend', color: '#F97316', type: 6),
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

/// Sheet thêm giao dịch chỉ được đóng khi người dùng lưu hoặc bấm huỷ — **không** theo
/// state của cubit.
///
/// Bản cũ có một BlocListener đóng sheet mỗi khi state thành TransactionLoaded. Từ khi
/// cubit phát Loaded ở mọi lượt nạp lại (kể cả do đồng bộ nền), listener đó vừa làm
/// sheet tự đóng lúc người dùng đang nhập, vừa gây pop hai lần lúc lưu — go_router ném
/// "You have popped the last page off of the stack".
void main() {
  late AppDatabase db;
  late TransactionCubit cubit;

  setUpAll(() => initializeDateFormatting('vi'));

  setUp(() async {
    registerNoPhotos();
    db = AppDatabase.forTesting(NativeDatabase.memory());

    await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
          walletId: 'w-1',
          name: 'Tiền mặt',
          initialBalance: Value(Money.toStorage(1000000)),
        ));

    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);

    cubit = TransactionCubit(TransactionRepositoryImpl(
      remoteDataSource: _EmptyRemote(),
      localDataSource: TransactionLocalDataSourceImpl(db),
      financeService: finance,
      outbox: SyncDao(db),
    ));

    sl.registerFactory<TransactionCubit>(() => cubit);
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
    sl.registerLazySingleton<CategoryRepository>(() => _FakeCategoryRepository());

    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerSingleton<CategorySortStore>(CategorySortStore(sl<SharedPreferences>()));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));
  });

  tearDown(() async {
    await sl.reset();
    await db.close();
  });

  testWidgets('cubit phát Loaded không làm sheet tự đóng', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: const AddTransactionSheet(),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionSheet), findsOneWidget);

    // Đúng thứ xảy ra khi một lượt đồng bộ nền hoàn tất trong lúc người dùng đang nhập.
    await cubit.loadTransactions();
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionSheet), findsOneWidget,
        reason: 'sheet phải còn nguyên, người dùng chưa lưu gì cả');
  });

  testWidgets('bố cục đúng như thiết kế: Huỷ, tiêu đề, ba tab, các dòng nhập',
      (tester) async {
    tester.view
      ..physicalSize = const Size(420, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: AddTransactionSheet()),
    ));
    await tester.pumpAndSettle();

    // "Huỷ" phải là nút bấm được, không phải chữ trần lẫn vào tiêu đề.
    expect(find.text('Huỷ'), findsOneWidget);
    expect(
      find.ancestor(of: find.text('Huỷ'), matching: find.byType(InkWell)),
      findsOneWidget,
    );
    expect(find.text('Thêm giao dịch'), findsOneWidget);

    for (final tab in ['Khoản chi', 'Khoản thu', 'Vay/Nợ']) {
      expect(find.text(tab), findsOneWidget);
    }

    expect(find.text('Số tiền'), findsOneWidget);
    expect(find.text('Chọn danh mục'), findsOneWidget);
    expect(find.text('Ghi chú'), findsOneWidget);
    expect(find.text('Lưu'), findsOneWidget);
  });

  testWidgets('hai nút mũi tên lùi/tiến một ngày', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      // Dòng ngày hiện thứ bằng tiếng Việt ("Thứ Hai, ..."); không khai rõ locale thì
      // môi trường test mặc định 'en' và lệch với chuỗi kỳ vọng tính bằng DateFormat 'vi'.
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: AddTransactionSheet()),
    ));
    await tester.pumpAndSettle();

    // Bàn phím số mở sẵn khi vào màn hình; đóng lại để thấy dòng ngày.
    await tester.tap(find.text('XONG'));
    await tester.pumpAndSettle();

    final today = 'Hôm nay, ${DateFormat('dd/MM').format(DateTime.now())}';
    final yesterday = DateFormat('EEEE, dd/MM/yyyy', 'vi')
        .format(DateTime.now().subtract(const Duration(days: 1)));

    expect(find.text(today), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();

    expect(find.text(yesterday), findsOneWidget,
        reason: 'ghi bù cho hôm qua là thao tác thường xuyên nhất');
  });

  /// Nhập tiền phải dùng bàn phím riêng, không phải bàn phím hệ thống — mới có phép
  /// tính và phím 000.
  testWidgets('nhập số tiền bằng bàn phím riêng, có cộng trừ', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: AddTransactionSheet()),
    ));
    await tester.pumpAndSettle();

    for (final key in ['4', '5', '000', '+', '5', '000']) {
      await tester.tap(find.text(key));
      await tester.pump();
    }

    // Biểu thức hiện nguyên văn để người dùng kiểm lại được phép tính.
    expect(find.text('45.000+5.000'), findsOneWidget);

    // Còn phép tính chưa ra kết quả thì nút hiện "=" thay vì "XONG".
    expect(find.text('='), findsOneWidget);
    expect(find.text('XONG'), findsNothing);

    await tester.tap(find.text('='));
    await tester.pump();

    // Bấm "=" chỉ rút gọn biểu thức, chưa đóng bàn phím — nút đổi lại thành "XONG".
    expect(find.text('50.000'), findsOneWidget, reason: 'rút gọn phép tính');
    expect(find.text('XONG'), findsOneWidget);

    await tester.tap(find.text('XONG'));
    await tester.pumpAndSettle();

    expect(find.text('50.000'), findsOneWidget, reason: 'chốt lại thành kết quả');
    expect(find.text('XONG'), findsNothing, reason: 'bàn phím đóng sau khi xong');
  });

  /// Form có bảy dòng nhập cộng bàn phím số; cao 92% màn hình là phải cuộn mới thấy hết.
  testWidgets('sheet cao hết màn hình, chỉ chừa thanh trạng thái', (tester) async {
    const screen = Size(420, 900);
    const statusBar = 44.0;

    // Đặt ở View như máy thật chứ không bọc MediaQuery: showModalBottomSheet xoá khoảng
    // chừa trên cùng khỏi MediaQuery, bọc tay thì test qua mà máy thật vẫn bị đè.
    tester.view
      ..physicalSize = screen
      ..devicePixelRatio = 1
      ..viewPadding = const FakeViewPadding(top: statusBar);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: AddTransactionSheet()),
    ));
    await tester.pumpAndSettle();

    final height = tester.getSize(find.byType(AddTransactionSheet)).height;

    expect(height, screen.height - statusBar);
  });

  /// Ghi chú nhập trong hộp riêng: gõ tại chỗ thì bàn phím hệ thống tranh chỗ với bàn
  /// phím số của ô số tiền, và ô chỉ cao hai dòng.
  testWidgets('chạm Ghi chú thì mở màn nhập, quay lại thì hiện trên dòng',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const Scaffold(body: AddTransactionSheet()),
    ));
    await tester.pumpAndSettle();

    // Đóng bàn phím số để thấy dòng ghi chú.
    await tester.tap(find.text('XONG'));
    await tester.pumpAndSettle();

    expect(find.text('Ghi chú'), findsOneWidget);

    await tester.tap(find.text('Ghi chú'));
    await tester.pumpAndSettle();

    expect(find.byType(NoteEditorPage), findsOneWidget, reason: 'màn ghi chú đã mở');
    expect(find.text('Nhập ghi chú'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Cà phê với khách');
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.byType(NoteEditorPage), findsNothing);
    expect(find.text('Cà phê với khách'), findsOneWidget);
  });

  /// Màn ghi chú không có nút Lưu: quay lại là lưu.
  testWidgets('quay lại từ màn ghi chú thì giữ nội dung vừa gõ', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const Scaffold(body: AddTransactionSheet()),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('XONG'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ghi chú'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Đã ghi');
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Đã ghi'), findsOneWidget);

    // Mở lại: nội dung cũ phải nằm sẵn trong ô để sửa tiếp.
    await tester.tap(find.text('Đã ghi'));
    await tester.pumpAndSettle();

    expect(find.byType(NoteEditorPage), findsOneWidget);
    expect(find.text('Đã ghi'), findsOneWidget);
  });

  testWidgets('sửa giao dịch, xoá trắng ghi chú rồi lưu thì ghi chú mất thật', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final existing = Transaction(
      id: 't-1',
      walletId: 'w-1',
      categoryId: 'c-1',
      description: 'Ăn uống',
      amount: 50000,
      type: TransactionType.expense,
      transactionDate: DateTime(2026, 8, 16, 12),
      note: 'Ghi chú cũ',
      createdAt: DateTime(2026, 8, 16, 12),
    );
    await TransactionLocalDataSourceImpl(db).saveTransaction(existing);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(body: AddTransactionSheet(existing: existing)),
            ),
          ),
          child: const Text('mở'),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    if (find.text('XONG').evaluate().isNotEmpty) {
      await tester.tap(find.text('XONG'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Ghi chú cũ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '');
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionSheet), findsNothing);
    final queued = (await db.select(db.syncQueue).get()).single;
    expect(queued.payload, contains('"note":""'));
    expect((await db.select(db.transactionsTable).get()).single.note, isNull);
  });

  group('nhắc người dùng trong lúc nhập', () {
    Future<void> open(WidgetTester tester) async {
      // Máy thấp thì nút Lưu ẩn khi bàn phím mở, nên phải đặt cỡ màn ở View.
      tester.view
        ..physicalSize = const Size(420, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: AddTransactionSheet()),
              ),
            ),
            child: const Text('mở'),
          ),
        ),
      ));
      await tester.tap(find.text('mở'));
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    bool canSave(WidgetTester tester) =>
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed != null;

    testWidgets('nút Lưu nói còn thiếu gì, khoản nợ phải có tên người', (tester) async {
      await open(tester);
      expect(find.text('Chưa nhập số tiền'), findsOneWidget);

      await tap(tester, '5');
      expect(find.text('Chưa chọn danh mục'), findsOneWidget);

      await tap(tester, 'Chọn danh mục');
      await tap(tester, 'Vay/Nợ');
      await tap(tester, 'Cho vay');
      expect(find.text('Chưa nhập tên người vay/cho vay'), findsOneWidget);
      expect(canSave(tester), isFalse);

      await tap(tester, 'Cho vay');
      await tap(tester, 'Khoản chi');
      await tap(tester, 'Ăn uống');
      expect(canSave(tester), isTrue, reason: 'khoản chi không cần tên người');
    });

    testWidgets('số tiền âm thì nói rõ phải lớn hơn 0', (tester) async {
      await open(tester);
      for (final key in ['5', '-', '8']) {
        // Số vừa gõ cũng hiện ở ô tiền phía trên; phím nằm sau nó.
        await tester.tap(find.text(key).last);
        await tester.pump();
      }
      expect(find.text('Số tiền phải lớn hơn 0'), findsOneWidget);
    });

    testWidgets('ngày mai thì báo số dư chưa đổi, hôm nay thì không', (tester) async {
      await open(tester);
      await tap(tester, 'XONG');
      expect(find.textContaining('Ghi trước'), findsNothing);

      await tester.tap(find.byIcon(Icons.chevron_right).at(2));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ghi trước'), findsOneWidget);
    });

    testWidgets('chưa nhập gì thì Huỷ đóng luôn', (tester) async {
      await open(tester);
      await tap(tester, 'Huỷ');
      expect(find.byType(AddTransactionSheet), findsNothing);
    });

    testWidgets('đã nhập thì Huỷ và nút quay lại đều hỏi trước', (tester) async {
      await open(tester);
      await tap(tester, '5');

      await tap(tester, 'Huỷ');
      expect(find.text('Bỏ giao dịch này?'), findsOneWidget);
      await tap(tester, 'Nhập tiếp');
      expect(find.byType(AddTransactionSheet), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, 'Bỏ');
      expect(find.byType(AddTransactionSheet), findsNothing);
    });
  });
}
