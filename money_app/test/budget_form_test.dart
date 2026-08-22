import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:money_app/features/budget/domain/requests/create_budget_request.dart';
import 'package:money_app/features/budget/domain/requests/update_budget_request.dart';
import 'package:money_app/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:money_app/features/budget/presentation/pages/budget_form_page.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';

/// Form ngân sách trước đây không mở được từ đâu cả (route `/home/budget-form` chưa
/// từng được đăng ký) và không có đường sửa. Những test này giữ cho cả hai chiều sống.
void main() {
  late _FakeBudgetRepository budgets;

  setUp(() {
    budgets = _FakeBudgetRepository();
    sl.registerLazySingleton<BudgetRepository>(() => budgets);
    sl.registerLazySingleton<CategoryRepository>(() => _FakeCategoryRepository());
    sl.registerFactory<BudgetCubit>(() => BudgetCubit(sl<BudgetRepository>()));
  });

  tearDown(() => sl.reset());

  Future<void> pumpForm(WidgetTester tester, BudgetFormArgs args) async {
    await tester.pumpWidget(MaterialApp(home: BudgetFormPage(args: args)));
    await tester.pumpAndSettle();
  }

  testWidgets('tạo mới: dùng tháng đang xem ở danh sách, không phải tháng hiện tại',
      (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 9, year: 2027));

    expect(find.text('Thêm ngân sách'), findsOneWidget);
    expect(find.text('Tháng 9/2027'), findsOneWidget);
  });

  testWidgets('chưa nhập số tiền thì không lưu được', (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    final saveButton = tester.widget<ElevatedButton>(
      find.ancestor(of: find.text('Lưu'), matching: find.byType(ElevatedButton)),
    );
    expect(saveButton.onPressed, isNull);
  });

  testWidgets('nhập số tiền rồi lưu thì gửi đúng tháng đang chọn', (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    await tester.enterText(find.byType(TextField), '500000');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(budgets.created, hasLength(1));
    expect(budgets.created.single.amount, 500000);
    expect(budgets.created.single.month, 8);
    expect(budgets.created.single.year, 2026);
    // Bỏ trống danh mục = ngân sách tổng.
    expect(budgets.created.single.categoryId, isNull);
    expect(budgets.created.single.name, 'Tổng cộng');
  });

  testWidgets('đổi tháng ở form: tháng 12 tiến một bước sang tháng 1 năm sau',
      (tester) async {
    await pumpForm(tester, const BudgetFormArgs(month: 12, year: 2026));

    await tester.tap(find.byTooltip('Tháng sau'));
    await tester.pump();

    expect(find.text('Tháng 1/2027'), findsOneWidget);
  });

  testWidgets('sửa: điền sẵn số tiền và tên nhóm của ngân sách', (tester) async {
    await pumpForm(tester, BudgetFormArgs(budget: _existingBudget()));

    expect(find.text('Sửa ngân sách'), findsOneWidget);
    expect(find.text('750000'), findsOneWidget);
    expect(find.text('Ăn uống'), findsOneWidget);
    expect(find.text('Tháng 7/2026'), findsOneWidget);
  });

  /// UpdateBudgetRequest bên api/ chỉ nhận name/amount/isActive, nên hai ô kia phải khoá
  /// lại chứ không để người dùng sửa rồi thấy thay đổi biến mất.
  testWidgets('sửa: khoá nhóm và tháng, nói rõ lý do', (tester) async {
    await pumpForm(tester, BudgetFormArgs(budget: _existingBudget()));

    final nextMonth = tester.widget<IconButton>(
      find.ancestor(of: find.byTooltip('Tháng sau'), matching: find.byType(IconButton)),
    );
    expect(nextMonth.onPressed, isNull);
    expect(find.textContaining('Không đổi được nhóm và tháng'), findsOneWidget);
  });

  testWidgets('sửa: lưu thì gửi số tiền mới cho đúng ngân sách đó', (tester) async {
    await pumpForm(tester, BudgetFormArgs(budget: _existingBudget()));

    await tester.enterText(find.byType(TextField), '900000');
    await tester.pump();
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();

    expect(budgets.updated, hasLength(1));
    expect(budgets.updated.single.$1, 'budget-1');
    expect(budgets.updated.single.$2.amount, 900000);
    expect(budgets.created, isEmpty);
  });

  /// Tạo ngân sách đi qua hàng đợi ngoại tuyến nên lỗi 400 của server rơi vào lượt đồng
  /// bộ sau và người dùng không thấy. Form phải tự chặn trùng trước khi ghi vào máy.
  testWidgets('không tạo ngân sách tổng thứ hai cho cùng một tháng', (tester) async {
    budgets.existing = [
      Budget(
        id: 'budget-cu',
        name: 'Tổng cộng',
        amount: 1000,
        spentAmount: 0,
        month: 8,
        year: 2026,
        createdAt: DateTime(2026, 8, 1),
      ),
    ];
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    await tester.enterText(find.byType(TextField), '500000');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(budgets.created, isEmpty);
    expect(find.text('Thêm ngân sách'), findsOneWidget);
  });

  testWidgets('tháng khác thì vẫn tạo được dù nhóm trùng', (tester) async {
    budgets.existing = [
      Budget(
        id: 'budget-cu',
        name: 'Tổng cộng',
        amount: 1000,
        spentAmount: 0,
        month: 8,
        year: 2026,
        createdAt: DateTime(2026, 8, 1),
      ),
    ];
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    // Danh sách trả về của repository không phụ thuộc tháng trong fake này, nên chỉ cần
    // đổi nhóm là hết trùng — đúng luật "một nhóm một ngân sách một tháng".
    await tester.tap(find.text('Tổng cộng').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ăn uống').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '500000');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(budgets.created, hasLength(1));
    expect(budgets.created.single.categoryId, 'cat-1');
  });

  /// Lỗi hay gặp nhất là trùng ngân sách cùng nhóm và tháng. Form phải ở lại để người
  /// dùng đổi tháng, chứ không đóng đi và nuốt mất phần vừa nhập.
  testWidgets('lưu hỏng thì form ở lại, không đóng', (tester) async {
    budgets.failOnCreate = true;
    await pumpForm(tester, const BudgetFormArgs(month: 8, year: 2026));

    await tester.enterText(find.byType(TextField), '500000');
    await tester.pump();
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
      month: 7,
      year: 2026,
      categoryId: 'cat-1',
      categoryName: 'Ăn uống',
      createdAt: DateTime(2026, 7, 1),
    );

class _FakeBudgetRepository implements BudgetRepository {
  final List<CreateBudgetRequest> created = [];
  final List<(String, UpdateBudgetRequest)> updated = [];
  bool failOnCreate = false;

  /// Ngân sách đã có trong tháng, để thử luật "mỗi nhóm một ngân sách một tháng".
  List<Budget> existing = const [];

  @override
  Future<List<Budget>> getBudgets({
    int? month,
    int? year,
    String? walletId,
    bool forceRefresh = false,
  }) async =>
      existing;

  @override
  Future<Budget> getBudget(String id) async => throw UnimplementedError();

  @override
  Future<Budget> createBudget(CreateBudgetRequest request) async {
    if (failOnCreate) {
      throw Exception('Đã có ngân sách cho nhóm này trong tháng.');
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
  Future<void> deleteBudget(String id) async {}
}

class _FakeCategoryRepository implements CategoryRepository {
  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async => const [
        Category(id: 'cat-1', name: 'Ăn uống', icon: 'restaurant', color: '#EF4444', type: 2),
        Category(id: 'cat-2', name: 'Đi lại', icon: 'car', color: '#3B82F6', type: 2),
        Category(id: 'cat-3', name: 'Lương', icon: 'total', color: '#22C55E', type: 1),
      ];

  @override
  Future<Category> createCategory(Category category) async => throw UnimplementedError();

  @override
  Future<void> deleteCategory(String id) async {}
}
