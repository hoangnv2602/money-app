import 'package:money_app/features/transaction/presentation/pages/transfer_page.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_form_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/preferences/last_wallet_store.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/overview_display_mode_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/transaction/presentation/pages/transaction_list_page.dart';
import 'package:money_app/features/transaction/presentation/widgets/transaction_day_card.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';

/// Ba giao dịch phủ đủ các trường mà ô tìm kiếm phải soi tới. Nhớ rằng dòng giao dịch
/// hiện **danh mục** làm tên và ghi chú (hoặc mô tả) làm dòng nhỏ bên dưới — nên tìm
/// "Bún bò" là tìm theo dòng nhỏ, còn "Ăn uống" là tìm theo tên.
final _seed = [
  Transaction(
    id: 'tx-1',
    walletId: 'w1',
    walletName: 'Tiền mặt',
    categoryName: 'Ăn uống',
    description: 'Bún bò',
    amount: 50000,
    type: TransactionType.expense,
    transactionDate: DateTime.now().subtract(const Duration(hours: 2)),
    createdAt: DateTime.now(),
  ),
  Transaction(
    id: 'tx-2',
    walletId: 'w2',
    walletName: 'Momo',
    categoryName: 'Đi lại',
    description: 'Xăng xe',
    note: 'đổ đầy bình',
    amount: 80000,
    type: TransactionType.expense,
    transactionDate: DateTime.now().subtract(const Duration(hours: 3)),
    createdAt: DateTime.now(),
  ),
  Transaction(
    id: 'tx-3',
    walletId: 'w1',
    walletName: 'Tiền mặt',
    categoryName: 'Lương',
    description: 'Lương tháng 8',
    amount: 20000000,
    type: TransactionType.income,
    transactionDate: DateTime.now().subtract(const Duration(hours: 4)),
    createdAt: DateTime.now(),
  ),
];

class _FakeTransactionRepository implements TransactionRepository {
  /// Mọi khoảng đã được hỏi tới — dùng để kiểm chứng đổi cách chia kỳ có thật sự đổi
  /// khoảng truy vấn, chứ không chỉ đổi cái nhãn.
  ///
  /// Phải giữ cả danh sách chứ không chỉ lần gọi cuối: sau khi nạp kỳ đang xem, màn
  /// hình nạp trước hai kỳ kề, nên lần gọi cuối cùng là của kỳ bên cạnh.
  static final deleted = <String>[];
  static final queried = <({DateTime? start, DateTime? end})>[];

  static const defaultTotals =
      TransactionTotals(income: 20000000, expense: 130000, count: 3);
  static TransactionTotals totals = defaultTotals;

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async {
    queried.add((start: startDate, end: endDate));
    return _seed;
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async =>
      totals;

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
  Future<void> deleteTransaction(String id) async => deleted.add(id);
}

class _FakeWalletRepository implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => [
        Wallet(
          id: 'w1',
          customerId: 'c1',
          name: 'Tiền mặt',
          balance: 1000000,
          isDefault: true,
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

  @override
  Future<Wallet> createWallet(CreateWalletRequest request) => throw UnimplementedError();
  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) =>
      throw UnimplementedError();
  @override
  Future<void> deleteWallet(String id) => throw UnimplementedError();
}

void main() {
  setUpAll(() async => initializeDateFormatting('vi'));

  setUp(() async {
    _FakeTransactionRepository.queried.clear();

    SharedPreferences.setMockInitialValues({});
    sl.registerLazySingleton<LastWalletStore>(
      () => LastWalletStore(sl<SharedPreferences>()),
    );
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    // Một giao dịch cũ để số kỳ vuốt được lùi tới tận đó, đủ chỗ cho mọi cách chia kỳ.
    await db.into(db.transactionsTable).insert(
          TransactionsTableCompanion.insert(
            transactionId: 'tx-cu',
            walletId: 'w1',
            description: 'Cũ',
            amount: 1000,
            transactionType: 2,
            transactionDate: DateTime.now().subtract(const Duration(days: 400)),
          ),
        );

    sl.registerLazySingleton<FinanceService>(
      () => FinanceService(FinanceLocalDataSourceImpl(db), db),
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

  Future<void> open(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TransactionListPage(),
    ));
    await tester.pumpAndSettle();
  }

  /// Mở danh sách "Khoảng thời gian" trong menu ba chấm.
  Future<void> openMenu(WidgetTester tester) async {
    // Quên hết những gì đã hỏi trước đó: chỉ quan tâm màn hình hỏi gì sau khi đổi cách
    // chia kỳ. Lần hỏi đầu tiên sau đó luôn là của kỳ đang xem, các lần sau là nạp
    // trước cho hai kỳ kề — nên phải soi đúng lần đầu, không phải "có mặt đâu đó".
    _FakeTransactionRepository.queried.clear();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Khoảng thời gian'));
    await tester.pumpAndSettle();
  }

  /// Kỳ mới bắt đầu đúng mùng 1 thì trùng với tháng vừa xem, màn hình dùng lại dữ liệu đã có và không hỏi.
  void expectAskedFrom(DateTime start) {
    final now = DateTime.now();
    if (start == DateTime(now.year, now.month)) return;
    expect(_FakeTransactionRepository.queried.first.start, start);
  }

  Future<void> search(WidgetTester tester, String keyword) async {
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), keyword);
    await tester.pumpAndSettle();
  }

  group('tìm kiếm', () {
    testWidgets('mở từ thông báo thì vào đúng ví đó và quay lại được', (tester) async {
      await open(tester);
      expect(find.byIcon(Icons.arrow_back), findsNothing);

      Navigator.of(tester.element(find.byType(TransactionListPage))).push(MaterialPageRoute<void>(
        builder: (_) => const TransactionListPage(initialWalletId: 'w2'),
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('Momo'), findsWidgets);
      expect(sl<LastWalletStore>().read(), isNot('w2'));

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionListPage), findsOneWidget);
    });

    testWidgets('thanh đầu có nút tìm và nút ba chấm', (tester) async {
      await open(tester);

      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
    });

    /// Ô tìm thay chỗ viên thuốc ví chứ không chen thêm một hàng: bật tắt mà cả màn
    /// hình tụt lên tụt xuống thì mỗi lần tìm là mỗi lần danh sách nhảy.
    testWidgets('bấm tìm thì ô nhập thay chỗ viên thuốc ví', (tester) async {
      await open(tester);
      expect(find.text('Tất cả ví'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      expect(find.text('Tất cả ví'), findsNothing);
      expect(find.text('Tìm theo tên, ghi chú, danh mục'), findsOneWidget);
    });

    testWidgets('lọc theo mô tả ở dòng nhỏ', (tester) async {
      await open(tester);
      await search(tester, 'bún');

      expect(find.textContaining('Bún bò'), findsOneWidget);
      expect(find.textContaining('đổ đầy bình'), findsNothing);
      expect(find.textContaining('Lương tháng 8'), findsNothing);
    });

    testWidgets('lọc theo ghi chú', (tester) async {
      await open(tester);
      await search(tester, 'đầy bình');

      expect(find.textContaining('đổ đầy bình'), findsOneWidget);
      expect(find.textContaining('Bún bò'), findsNothing);
    });

    /// Danh mục là chữ to nhất trên dòng giao dịch; gõ đúng thứ đang nhìn thấy mà không
    /// ra gì thì người dùng tưởng tìm kiếm hỏng.
    testWidgets('lọc theo danh mục', (tester) async {
      await open(tester);
      await search(tester, 'ăn uống');

      expect(find.textContaining('Bún bò'), findsOneWidget);
      expect(find.textContaining('đổ đầy bình'), findsNothing);
    });

    testWidgets('không phân biệt hoa thường', (tester) async {
      await open(tester);
      await search(tester, 'BÚN');

      expect(find.textContaining('Bún bò'), findsOneWidget);
    });

    testWidgets('không khớp gì thì nói rõ, không để màn hình trống', (tester) async {
      await open(tester);
      await search(tester, 'xyz');

      expect(find.textContaining('Không tìm thấy giao dịch nào khớp'), findsOneWidget);
    });

    /// Tổng thu/chi là của cả kỳ; để nguyên nó cạnh một danh sách đã bị cắt bớt là nói
    /// dối, nên lúc đang lọc phải thay bằng số kết quả.
    testWidgets('đang lọc thì thay khối tổng bằng số kết quả', (tester) async {
      await open(tester);
      expect(find.text('Tiền vào'), findsOneWidget);

      await search(tester, 'bún');

      expect(find.text('Tiền vào'), findsNothing);
      expect(find.textContaining('1 giao dịch đã tải khớp'), findsOneWidget);
    });

    testWidgets('đóng tìm kiếm thì danh sách và khối tổng trở lại đầy đủ',
        (tester) async {
      await open(tester);
      await search(tester, 'bún');

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('Tất cả ví'), findsOneWidget);
      expect(find.text('Tiền vào'), findsOneWidget);
      expect(find.textContaining('đổ đầy bình'), findsOneWidget);
      expect(find.textContaining('Bún bò'), findsOneWidget);
    });

    /// Mở lại ô tìm mà từ khoá cũ còn nguyên thì người dùng thấy danh sách đã bị cắt
    /// mà không hiểu vì sao.
    testWidgets('đóng rồi mở lại thì ô tìm sạch', (tester) async {
      await open(tester);
      await search(tester, 'bún');

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      expect(find.text('bún'), findsNothing);
      expect(find.textContaining('đổ đầy bình'), findsOneWidget);
    });
  });

  group('menu ba chấm', () {
    testWidgets('bấm icon ba chấm hiện đủ các mục', (tester) async {
      await open(tester);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      for (final label in [
        'Chia sẻ ví',
        'Khoảng thời gian',
        'Loại giao dịch',
        'Cách hiển thị',
        'Xem theo lịch',
        'Tìm kiếm nâng cao',
        'Xem theo nhóm',
        'Xoá nhiều giao dịch',
        'Chuyển tiền đến ví khác',
        'Điều chỉnh số dư',
        'Đồng bộ ví',
        'Sửa ví',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('sửa ví lúc đang xem gộp thì hỏi sửa ví nào', (tester) async {
      await open(tester);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sửa ví'));
      await tester.pumpAndSettle();
      expect(find.text('Chọn ví'), findsOneWidget);

      await tester.tap(find.text('Tiền mặt').last);
      await tester.pumpAndSettle();
      expect(find.byType(WalletFormPage), findsOneWidget);
    });

    testWidgets('mở được màn chuyển tiền', (tester) async {
      await open(tester);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chuyển tiền đến ví khác'));
      await tester.pumpAndSettle();

      expect(find.byType(TransferPage), findsOneWidget);
    });

    /// Bộ lọc nằm trong nút ba chấm, không bày thành hàng nút ngoài màn hình.
    testWidgets('lọc loại giao dịch trong menu, đang lọc thì có nhãn để bỏ', (tester) async {
      await open(tester);
      for (final label in ['Chi tiêu', 'Thu nhập', 'Vay/Nợ', 'Chuyển ví']) {
        expect(find.text(label), findsNothing, reason: label);
      }

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Loại giao dịch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thu nhập'));
      await tester.pumpAndSettle();

      expect(find.text('Lương'), findsOneWidget);
      expect(find.text('Ăn uống'), findsNothing);
      expect(find.text('Thu nhập'), findsOneWidget, reason: 'nhãn đang lọc');

      await tester.tap(find.byTooltip('Bỏ lọc'));
      await tester.pumpAndSettle();

      expect(find.text('Ăn uống'), findsOneWidget);
      expect(find.text('Thu nhập'), findsNothing);
    });

    testWidgets('lựa chọn mở ngay trong khung menu, bấm tiêu đề để quay lại', (tester) async {
      await open(tester);
      final button = tester.getRect(find.byTooltip('Tuỳ chọn'));

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Khoảng thời gian')).dy,
          lessThan(button.bottom + 40), reason: 'bung ra tại nút, không trượt từ đáy');

      await tester.tap(find.text('Khoảng thời gian'));
      await tester.pumpAndSettle();
      expect(find.text('Đồng bộ ví'), findsNothing);
      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(find.text('Khoảng thời gian'));
      await tester.pumpAndSettle();
      expect(find.text('Đồng bộ ví'), findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Đồng bộ ví'), findsNothing, reason: 'chạm ngoài thì đóng');
    });

    testWidgets('màn hình thấp vẫn kéo tới được mục cuối', (tester) async {
      await open(tester);
      await tester.binding.setSurfaceSize(const Size(568, 320));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Đồng bộ ví'));

      expect(tester.takeException(), isNull);
    });

    testWidgets('bấm "Xoá nhiều giao dịch" thì bật chế độ chọn nhiều', (tester) async {
      await open(tester);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xoá nhiều giao dịch'));
      await tester.pumpAndSettle();

      expect(find.text('Đã chọn 0'), findsOneWidget);
      expect(find.byIcon(Icons.circle_outlined), findsWidgets);

      // Chạm một dòng thì chọn, không mở màn chi tiết (nếu mở, dòng "Đã chọn" biến mất
      // vì màn chi tiết đã đẩy đè lên trên).
      await tester.tap(find.textContaining('Bún bò'));
      await tester.pumpAndSettle();

      expect(find.text('Đã chọn 1'), findsOneWidget);
    });
  });

  group('nhấn giữ một giao dịch', () {
    Future<void> hold(WidgetTester tester) async {
      await open(tester);
      await tester.longPress(find.textContaining('Bún bò'));
      await tester.pumpAndSettle();
    }

    testWidgets('hiện thẻ xem nhanh và bốn việc làm được', (tester) async {
      await hold(tester);
      for (final label in ['Sửa', 'Sao chép', 'Chọn nhiều', 'Xoá']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.textContaining('Bún bò'), findsNWidgets(2));
    });

    testWidgets('"Chọn nhiều" thì chọn sẵn luôn dòng vừa giữ', (tester) async {
      await hold(tester);
      await tester.tap(find.text('Chọn nhiều'));
      await tester.pumpAndSettle();
      expect(find.text('Đã chọn 1'), findsOneWidget);

      // Đang chọn nhiều thì nhấn giữ không mở menu chen vào.
      await tester.longPress(find.textContaining('Bún bò'));
      await tester.pumpAndSettle();
      expect(find.text('Sao chép'), findsNothing);
    });

    testWidgets('xoá thì hỏi lại trước, huỷ là không mất gì', (tester) async {
      _FakeTransactionRepository.deleted.clear();
      sl.registerSingleton<TransactionRepository>(_FakeTransactionRepository());

      await hold(tester);
      await tester.tap(find.text('Xoá'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Huỷ'));
      await tester.pumpAndSettle();
      expect(_FakeTransactionRepository.deleted, isEmpty);

      await tester.longPress(find.textContaining('Bún bò'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xoá'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Xoá'));
      await tester.pumpAndSettle();
      expect(_FakeTransactionRepository.deleted, hasLength(1));
    });
  });

  Future<void> chooseMenu(WidgetTester tester, List<String> path) async {
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    for (final label in path) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('xem theo danh mục thì mỗi danh mục một thẻ, đổi lại được', (tester) async {
    await open(tester);
    expect(find.byType(TransactionDayCard), findsWidgets);

    await chooseMenu(tester, ['Cách hiển thị', 'Theo danh mục']);
    expect(find.byType(TransactionDayCard), findsNothing);
    expect(find.byType(TransactionCategoryCard), findsWidgets);

    await chooseMenu(tester, ['Cách hiển thị', 'Theo giao dịch']);
    expect(find.byType(TransactionCategoryCard), findsNothing);
  });

  testWidgets('số dư cuối ngày ẩn khi đang lọc', (tester) async {
    await open(tester);
    expect(find.text('Số dư cuối ngày'), findsWidgets);

    await search(tester, 'bún');
    expect(find.text('Số dư cuối ngày'), findsNothing);
  });

  testWidgets('tìm nâng cao: lọc theo loại trong toàn bộ lịch sử', (tester) async {
    sl.registerLazySingleton<TransactionRepository>(_FakeTransactionRepository.new);
    await open(tester);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tìm kiếm nâng cao'));
    await tester.pumpAndSettle();
    _FakeTransactionRepository.queried.clear();

    await tester.tap(find.text('Thu nhập').first);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Tìm kiếm'));
    await tester.pumpAndSettle();

    expect(_FakeTransactionRepository.queried.single, (start: null, end: null));
    expect(find.text('1 giao dịch'), findsOneWidget);
    expect(find.text('Lương'), findsOneWidget);
    expect(find.text('Đi lại'), findsNothing);
  });

  testWidgets('tiền vào, tiền ra, chênh lệch mỗi số một dòng, số lớn không vỡ', (tester) async {
    _FakeTransactionRepository.totals = const TransactionTotals(
      income: 123456789000,
      expense: 98765432000,
      count: 3,
    );
    addTearDown(
        () => _FakeTransactionRepository.totals = _FakeTransactionRepository.defaultTotals);
    await open(tester);
    // Đổi cỡ màn hình thật chứ không chỉ khung vẽ: số tiền co theo bề rộng màn hình.
    await tester.binding.setSurfaceSize(null);
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(TransactionListPage)).width, 320);
    double y(String text) => tester.getCenter(find.text(text)).dy;
    expect(y('Tiền vào'), lessThan(y('Tiền ra')));
    expect(y('Tiền ra'), lessThan(y('Chênh lệch')));
    expect(y('+123.456.789.000 đ'), closeTo(y('Tiền vào'), 2));
    expect(y('-98.765.432.000 đ'), closeTo(y('Tiền ra'), 2));
    expect(y('+24.691.357.000 đ'), closeTo(y('Chênh lệch'), 2));
    expect(tester.takeException(), isNull);
  });

  group('menu chia kỳ', () {
    testWidgets('có đủ bốn cách chia kỳ', (tester) async {
      await open(tester);
      await openMenu(tester);

      for (final label in [
        'Theo tuần',
        'Theo tháng',
        'Theo quý',
        'Khoảng thời gian tuỳ chọn',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
    });

    /// Không có dấu tích thì mở menu ra không biết mình đang xem theo cách nào.
    testWidgets('đánh dấu cách đang xem', (tester) async {
      await open(tester);
      await openMenu(tester);

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(
        tester.getTopLeft(find.byIcon(Icons.check)).dy,
        tester.getTopLeft(find.text('Theo tháng')).dy -
            (tester.getSize(find.byIcon(Icons.check)).height -
                    tester.getSize(find.text('Theo tháng')).height) /
                2,
        reason: 'dấu tích phải nằm ở dòng "Theo tháng"',
      );
    });

    testWidgets('chọn theo tuần thì tab đổi thành tuần', (tester) async {
      await open(tester);
      expect(find.text('Tháng này'), findsOneWidget);

      await openMenu(tester);
      await tester.tap(find.text('Theo tuần'));
      await tester.pumpAndSettle();

      expect(find.text('Tuần này'), findsOneWidget);
      expect(find.text('Tháng này'), findsNothing);
    });

    /// Đổi nhãn thôi thì vô nghĩa — khoảng truy vấn phải đổi theo, nếu không màn hình
    /// ghi "Tuần này" mà vẫn hiện dữ liệu cả tháng.
    testWidgets('chọn theo tuần thì truy vấn từ Thứ 2 của tuần này', (tester) async {
      await open(tester);

      await openMenu(tester);
      await tester.tap(find.text('Theo tuần'));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));

      expectAskedFrom(monday);
    });

    testWidgets('chọn theo quý thì tab đổi và truy vấn từ đầu quý', (tester) async {
      await open(tester);

      await openMenu(tester);
      await tester.tap(find.text('Theo quý'));
      await tester.pumpAndSettle();

      expect(find.text('Quý này'), findsOneWidget);

      final now = DateTime.now();
      expectAskedFrom(DateTime(now.year, ((now.month - 1) ~/ 3) * 3 + 1));
    });

    /// Đổi cách xem chứ không đổi chỗ đang đứng: giữ nguyên chỉ số cũ thì "3 tháng
    /// trước" biến thành "3 tuần trước".
    testWidgets('đổi cách chia kỳ thì quay về kỳ đang diễn ra', (tester) async {
      await open(tester);

      await tester.tap(find.byTooltip('Kỳ trước'));
      await tester.pumpAndSettle();

      await openMenu(tester);
      await tester.tap(find.text('Theo tuần'));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));

      expectAskedFrom(monday);
    });
  });

  group('khoảng thời gian tuỳ chọn', () {
    /// Hai lịch liên tiếp trông y hệt nhau, phải có tiêu đề mới biết đang chọn cái nào.
    testWidgets('hỏi từ ngày rồi đến ngày', (tester) async {
      await open(tester);
      await openMenu(tester);

      await tester.tap(find.text('Khoảng thời gian tuỳ chọn'));
      await tester.pumpAndSettle();

      expect(find.text('Từ ngày'), findsOneWidget);

      await tester.tap(find.text('3').first);
      await tester.pumpAndSettle();

      expect(find.text('Đến ngày'), findsOneWidget);
    });

    testWidgets('chọn xong thì thanh kỳ thành chính khoảng đó', (tester) async {
      await open(tester);
      await openMenu(tester);

      await tester.tap(find.text('Khoảng thời gian tuỳ chọn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('9').first);
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final month = now.month.toString().padLeft(2, '0');

      expect(find.text('03/$month/${now.year} - 09/$month/${now.year}'), findsOneWidget);
      // Ba tab tháng nhường chỗ: khoảng tự đặt không có kỳ nào bên cạnh để vuốt sang.
      expect(find.text('Tháng này'), findsNothing);
      expect(find.text('Tương lai'), findsNothing);
    });

    /// Mốc cuối phải là hết ngày, nếu không thì mất sạch giao dịch của chính ngày đó.
    testWidgets('truy vấn trọn từ đầu ngày đầu tới hết ngày cuối', (tester) async {
      await open(tester);
      await openMenu(tester);

      await tester.tap(find.text('Khoảng thời gian tuỳ chọn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('9').first);
      await tester.pumpAndSettle();

      final now = DateTime.now();

      expect(_FakeTransactionRepository.queried.first, (
        start: DateTime(now.year, now.month, 3),
        end: DateTime(now.year, now.month, 9, 23, 59, 59),
      ));
    });

    /// Huỷ giữa chừng mà vẫn chuyển sang chế độ tuỳ chọn thì người dùng bị bỏ lại ở một
    /// khoảng rỗng, không hiểu dữ liệu đi đâu.
    testWidgets('huỷ giữa chừng thì giữ nguyên cách đang xem', (tester) async {
      await open(tester);
      await openMenu(tester);

      await tester.tap(find.text('Khoảng thời gian tuỳ chọn'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Huỷ'));
      await tester.pumpAndSettle();

      expect(find.text('Tháng này'), findsOneWidget);
    });
  });
}
