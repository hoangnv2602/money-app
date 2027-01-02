import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/features/category/domain/services/category_sort.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/budget/domain/entities/budget_period_type.dart';
import 'package:money_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:money_app/features/budget/domain/requests/create_budget_request.dart';
import 'package:money_app/features/budget/domain/requests/update_budget_request.dart';
import 'package:money_app/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:money_app/features/budget/presentation/pages/budget_form_page.dart';
import 'package:money_app/features/budget/presentation/pages/budget_list_page.dart';
import 'package:money_app/features/budget/presentation/pages/finished_budgets_page.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/entities/category_group.dart';
import 'package:money_app/features/category/domain/requests/create_category_request.dart';
import 'package:money_app/features/category/domain/requests/update_category_request.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/transaction/presentation/widgets/amount_field.dart';
import 'package:money_app/features/transaction/presentation/widgets/amount_keypad.dart';

/// Form ngân sách trước đây không mở được từ đâu cả (route `/home/budget-form` chưa
/// từng được đăng ký) và không có đường sửa. Những test này giữ cho cả hai chiều sống.
void main() {
  late _FakeBudgetRepository budgets;
  late _FakeFinance finance;

  setUp(() async {
    budgets = _FakeBudgetRepository();
    finance = _FakeFinance();
    sl.registerLazySingleton<FinanceService>(() => finance);
    sl.registerLazySingleton<BudgetRepository>(() => budgets);
    sl.registerLazySingleton<CategoryRepository>(() => _FakeCategoryRepository());
    sl.registerFactory<BudgetCubit>(() => BudgetCubit(sl<BudgetRepository>()));

    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerSingleton<CategorySortStore>(CategorySortStore(sl<SharedPreferences>()));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));
  });

  tearDown(() => sl.reset());

  Future<void> pumpForm(WidgetTester tester, BudgetFormArgs args) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: BudgetFormPage(args: args),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('lọc loại kỳ nằm trong nút ba chấm, có nhãn để bỏ lọc', (tester) async {
    budgets.existing = [_existingBudget()];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const BudgetListPage(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Quý'), findsNothing);

    await tester.tap(find.byTooltip('Tuỳ chọn'));
    await tester.pumpAndSettle();
    expect(find.text('Tải lại'), findsOneWidget);
    await tester.tap(find.text('Loại kỳ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quý'));
    await tester.pumpAndSettle();

    const empty = 'Không có ngân sách nào thuộc loại kỳ này';
    expect(find.text(empty), findsOneWidget);

    await tester.tap(find.byTooltip('Bỏ lọc'));
    await tester.pumpAndSettle();
    expect(find.text(empty), findsNothing);
    expect(find.text('Quý'), findsNothing);
  });

  /// Gõ số tiền qua bàn phím tính tiền riêng — đúng cách người dùng thật nhập số kể từ
  /// khi ô tiền chuyển sang dùng chung [AmountField]/[AmountKeypad] với màn Thêm giao
  /// dịch, thay cho bàn phím hệ thống của [TextField] trước đây.
  Future<void> enterAmount(WidgetTester tester, String digits) async {
    // Chưa mở thì mới cần chạm mở — tạo mới đã tự mở sẵn bàn phím (autofocus), chạm lại
    // trúng đúng ô đang bị bàn phím che nên vô ích.
    if (find.byType(AmountKeypad).evaluate().isEmpty) {
      await tester.tap(find.byType(AmountField));
      await tester.pump();
    }

    // Xoá sạch trước: đang sửa thì ô đã có sẵn số cũ, gõ thẳng số mới vào sẽ nối đuôi
    // thay vì thay thế, đúng như bàn phím tính tiền hoạt động thật.
    await tester.tap(find.descendant(of: find.byType(AmountKeypad), matching: find.text('C')));
    await tester.pump();

    for (final digit in digits.split('')) {
      await tester.tap(find.descendant(
        of: find.byType(AmountKeypad),
        matching: find.text(digit),
      ));
      await tester.pump();
    }

    await tester.tap(find.text('XONG'));
    await tester.pump();
  }

  Future<void> pickScope(WidgetTester tester, String scope) async {
    await tester.tap(find.text('Tổng cộng').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(scope).last);
    await tester.pumpAndSettle();
  }

  Future<void> pickCategories(WidgetTester tester, List<String> names) async {
    await pickScope(tester, 'Chọn danh mục');
    for (final name in names) {
      await tester.tap(find.text(name).last);
      await tester.pump();
    }
    await tester.tap(find.textContaining('Xong ('));
    await tester.pumpAndSettle();
  }

  testWidgets('chọn cha thì con đang chọn gộp vào cha, không đếm hai lần', (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));
    await pickScope(tester, 'Chọn danh mục');
    await tester.tap(find.text('Đi chợ'));
    await tester.pump();
    await tester.tap(find.text('Ăn uống'));
    await tester.pump();

    expect(find.text('Xong (1)'), findsOneWidget);
    expect(find.text('Đã gồm trong Ăn uống'), findsOneWidget);
    await tester.tap(find.text('Đi chợ'));
    await tester.pump();
    expect(find.text('Xong (1)'), findsOneWidget);
  });

  testWidgets('ngân sách cho các danh mục còn lại', (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));
    await pickScope(tester, 'Các danh mục còn lại');
    await enterAmount(tester, '500000');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    final request = budgets.created.single;
    expect(request.isRemaining, isTrue);
    expect(request.categoryId, isNull);
    expect(request.name, 'Các danh mục còn lại');
  });

  testWidgets('trùng thì nói lý do ngay trên form', (tester) async {
    budgets.existing = [_budgetOverlappingAugust2026()];
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));
    await enterAmount(tester, '500000');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(budgets.created, isEmpty);
    expect(find.textContaining('Đã có ngân sách "Tổng cộng" cho kỳ'), findsOneWidget);
  });

  testWidgets('ngân sách theo tiền của ví mặc định, không mặc nhiên là VND', (tester) async {
    finance.currency = 'USD';
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));
    await enterAmount(tester, '500');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(budgets.created.single.currency, 'USD');
  });

  testWidgets('trang đã kết thúc gom theo tháng', (tester) async {
    budgets.existing = [_existingBudget()];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const FinishedBudgetsPage(categories: {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Ăn uống'), findsOneWidget);
    expect(find.textContaining('7/2026'), findsOneWidget);
  });

  testWidgets('tạo mới: dùng tháng đang xem ở danh sách, không phải tháng hiện tại',
      (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 9, year: 2027));

    expect(find.text('Thêm ngân sách'), findsOneWidget);
    expect(find.text('01/09/2027 - 30/09/2027'), findsOneWidget);
  });

  testWidgets('chưa nhập số tiền thì không lưu được', (tester) async {
    tester.view
      ..physicalSize = const Size(420, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    final saveButton = tester.widget<ElevatedButton>(
      find.ancestor(of: find.text('Lưu'), matching: find.byType(ElevatedButton)),
    );
    expect(saveButton.onPressed, isNull);
  });

  testWidgets('nhập số tiền rồi lưu thì gửi đúng tháng đang chọn', (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    await enterAmount(tester, '500000');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(budgets.created, hasLength(1));
    final request = budgets.created.single;
    expect(request.amount, 500000);
    expect(request.periodType, BudgetPeriodType.month);
    expect(request.referenceDate!.year, 2026);
    expect(request.referenceDate!.month, 8);
    // Bỏ trống danh mục = ngân sách tổng.
    expect(request.categoryId, isNull);
    expect(request.name, 'Tổng cộng');
    expect(request.isRecurring, isFalse);
  });

  testWidgets('đổi tháng ở form: tháng 12 tiến một bước sang tháng 1 năm sau',
      (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 12, year: 2026));

    // Tạo mới thì bàn phím số mở sẵn (autofocus), che mất phần dưới màn hình nhỏ —
    // phải đóng lại mới chạm được tới nút đổi tháng, đúng như người dùng thật.
    await tester.tap(find.text('XONG'));
    await tester.pump();

    await tester.tap(find.byTooltip('Tháng sau'));
    await tester.pump();

    expect(find.text('01/01/2027 - 31/01/2027'), findsOneWidget);
  });

  testWidgets('sửa: điền sẵn số tiền và tên nhóm của ngân sách', (tester) async {
    await pumpForm(tester, BudgetFormArgs(budget: _existingBudget()));

    expect(find.text('Sửa ngân sách'), findsOneWidget);
    expect(find.text('750.000'), findsOneWidget);
    expect(find.text('Ăn uống'), findsOneWidget);
    expect(find.text('01/07/2026 - 31/07/2026'), findsOneWidget);
  });

  testWidgets('chọn danh mục cha thì nói rõ có tính cả danh mục con', (tester) async {
    await pumpForm(tester, const BudgetFormArgs());
    expect(find.textContaining('Tính cả'), findsNothing);

    await pickCategories(tester, ['Ăn uống']);
    expect(find.text('Tính cả khoản chi ở danh mục con: Đi chợ'), findsOneWidget);
  });

  /// UpdateBudgetRequest bên api/ chỉ nhận name/amount/isActive/isRecurring, nên hai ô
  /// kia phải khoá lại chứ không để người dùng sửa rồi thấy thay đổi biến mất.
  testWidgets('sửa: khoá nhóm và kỳ áp dụng, nói rõ lý do', (tester) async {
    await pumpForm(tester, BudgetFormArgs(budget: _existingBudget()));

    final nextMonth = tester.widget<IconButton>(
      find.ancestor(of: find.byTooltip('Tháng sau'), matching: find.byType(IconButton)),
    );
    expect(nextMonth.onPressed, isNull);
    expect(find.textContaining('Không đổi được danh mục và kỳ áp dụng'), findsOneWidget);
  });

  testWidgets('sửa: xoá được ngay trong form, có hỏi lại', (tester) async {
    await pumpForm(tester, const BudgetFormArgs());
    expect(find.byTooltip('Xoá'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pumpForm(tester, BudgetFormArgs(budget: _existingBudget()));
    await tester.tap(find.byTooltip('Xoá'));
    await tester.pumpAndSettle();
    expect(budgets.deleted, isEmpty);

    await tester.tap(find.widgetWithText(TextButton, 'Xoá'));
    await tester.pumpAndSettle();
    expect(budgets.deleted, ['budget-1']);
  });

  testWidgets('sửa: lưu thì gửi số tiền mới cho đúng ngân sách đó', (tester) async {
    await pumpForm(tester, BudgetFormArgs(budget: _existingBudget()));

    await enterAmount(tester, '900000');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(budgets.updated, hasLength(1));
    expect(budgets.updated.single.$1, 'budget-1');
    expect(budgets.updated.single.$2.amount, 900000);
    expect(budgets.created, isEmpty);
  });

  /// Tạo ngân sách đi qua hàng đợi ngoại tuyến nên lỗi 400 của server rơi vào lượt đồng
  /// bộ sau và người dùng không thấy. Form phải tự chặn trùng trước khi ghi vào máy.
  testWidgets('không tạo ngân sách tổng thứ hai chồng kỳ', (tester) async {
    budgets.existing = [_budgetOverlappingAugust2026()];
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    await enterAmount(tester, '500000');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(budgets.created, isEmpty);
    expect(find.text('Thêm ngân sách'), findsOneWidget);
  });

  testWidgets('kỳ khác không chồng lấp thì vẫn tạo được dù nhóm trùng', (tester) async {
    budgets.existing = [_budgetOverlappingAugust2026()];
    // Tháng 10 không chồng lấp với kỳ tháng 8 đã có ở trên.
    await pumpForm(tester, const BudgetFormArgs(month: 10, year: 2026));

    await enterAmount(tester, '500000');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(budgets.created, hasLength(1));
    expect(budgets.created.single.categoryId, isNull);
  });

  testWidgets('nhóm khác thì vẫn tạo được dù chồng kỳ', (tester) async {
    budgets.existing = [_budgetOverlappingAugust2026()];
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    // Danh sách trả về của repository không phụ thuộc kỳ trong fake này, nên chỉ cần
    // đổi nhóm là hết trùng — đúng luật "một nhóm một ngân sách một kỳ".
    await pickCategories(tester, ['Ăn uống']);

    await enterAmount(tester, '500000');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(budgets.created, hasLength(1));
    expect(budgets.created.single.categoryId, 'cat-1');
  });

  /// Lỗi hay gặp nhất là chồng kỳ cùng nhóm. Form phải ở lại để người dùng đổi kỳ, chứ
  /// không đóng đi và nuốt mất phần vừa nhập.
  testWidgets('lưu hỏng thì form ở lại, không đóng', (tester) async {
    budgets.failOnCreate = true;
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    await enterAmount(tester, '500000');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Thêm ngân sách'), findsOneWidget);
    expect(find.text('Lưu'), findsOneWidget);
  });
}

Budget _existingBudget() => Budget(
      id: 'budget-1',
      name: 'Ăn uống',
      amount: 750000,
      spentAmount: 120000,
      periodType: BudgetPeriodType.month,
      startDate: DateTime.utc(2026, 7, 1),
      endDate: DateTime.utc(2026, 7, 31),
      categoryId: 'cat-1',
      categoryName: 'Ăn uống',
      createdAt: DateTime(2026, 7, 1),
    );

/// Ngân sách tổng đã có, phủ đúng tháng 8/2026 — dùng để thử luật "một nhóm một ngân
/// sách một kỳ, hai kỳ không được chồng lấp".
Budget _budgetOverlappingAugust2026() => Budget(
      id: 'budget-cu',
      name: 'Tổng cộng',
      amount: 1000,
      spentAmount: 0,
      periodType: BudgetPeriodType.month,
      startDate: DateTime.utc(2026, 8, 1),
      endDate: DateTime.utc(2026, 8, 31),
      createdAt: DateTime(2026, 8, 1),
    );

class _FakeBudgetRepository implements BudgetRepository {
  final List<CreateBudgetRequest> created = [];
  final List<(String, UpdateBudgetRequest)> updated = [];
  final List<String> deleted = [];
  bool failOnCreate = false;

  /// Ngân sách đã có, để thử luật "mỗi nhóm một ngân sách một kỳ, không chồng lấp".
  List<Budget> existing = const [];

  @override
  Future<List<Budget>> getBudgets({
    String? walletId,
    bool forceRefresh = false,
  }) async =>
      existing;

  @override
  Future<List<Budget>> getBudgetsInRange(DateTime from, DateTime to) async => existing;

  @override
  Future<List<Budget>> getFinishedBudgets(DateTime today) async => existing;

  @override
  Future<Budget> getBudget(String id) async => throw UnimplementedError();

  @override
  Future<Budget> createBudget(CreateBudgetRequest request) async {
    if (failOnCreate) {
      throw Exception('Đã có ngân sách cho nhóm này trùng kỳ.');
    }
    created.add(request);
    return _existingBudget();
  }

  @override
  Future<Budget> updateBudget(String id, UpdateBudgetRequest request) async {
    updated.add((id, request));
    return _existingBudget();
  }

  @override
  Future<void> deleteBudget(String id) async => deleted.add(id);
}

class _FakeCategoryRepository implements CategoryRepository {
  @override
  Future<void> mergeCategory(String id, String targetId) => throw UnimplementedError();

  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async => const [
        Category(id: 'cat-1', name: 'Ăn uống', icon: 'restaurant', color: '#EF4444', type: 2),
        Category(
            id: 'cat-1a', name: 'Đi chợ', icon: 'shopping_cart', color: '#EF4444', parentCategoryId: 'cat-1'),
        Category(id: 'cat-2', name: 'Đi lại', icon: 'car', color: '#3B82F6', type: 2),
        Category(id: 'cat-3', name: 'Lương', icon: 'total', color: '#22C55E', type: 1),
      ];

  @override
  Future<List<CategoryGroup>> getCategoryGroups() async => throw UnimplementedError();
  @override
  Future<Category> createCategory(CreateCategoryRequest request) async => throw UnimplementedError();
  @override
  Future<Category> updateCategory(String id, UpdateCategoryRequest request) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteCategory(String id) async {}
}

class _FakeFinance extends Fake implements FinanceService {
  String currency = 'VND';

  @override
  Future<String> resolveCurrency(String? walletId) async => currency;
}
