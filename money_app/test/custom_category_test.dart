import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/core/plan/plan_limits.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/utils/category_icon_set.dart';
import 'package:money_app/core/utils/category_icons.dart';
import 'package:money_app/core/widgets/category_glyph.dart';
import 'package:path_parsing/path_parsing.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/entities/category_group.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/category/domain/requests/create_category_request.dart';
import 'package:money_app/features/category/domain/requests/update_category_request.dart';
import 'package:money_app/features/category/presentation/cubit/category_cubit.dart';
import 'package:money_app/features/category/presentation/pages/category_form_page.dart';
import 'package:money_app/features/category/presentation/pages/category_list_page.dart';
import 'package:money_app/features/category/presentation/pages/category_picker_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

import 'support/fake_plan_limits.dart';
import 'support/category_sort.dart';

Category _category(String id, {bool isSystem = false, bool isActive = true}) => Category(
      id: id,
      name: id,
      icon: 'star',
      color: '#2563EB',
      type: 2,
      groupName: 'Sinh hoạt',
      isSystem: isSystem,
      isActive: isActive,
    );

class _FakeRepository implements CategoryRepository {
  List<Category> categories = [_category('Có sẵn', isSystem: true), _category('Của tôi')];
  final List<CreateCategoryRequest> created = [];
  final Map<String, UpdateCategoryRequest> updated = {};
  Object? deleteFailure;
  final List<String> merged = [];

  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async => categories;

  @override
  Future<List<CategoryGroup>> getCategoryGroups() async => const [
        CategoryGroup(id: 'g-chi', name: 'Sinh hoạt', types: {2}),
        CategoryGroup(id: 'g-thu', name: 'Lương', types: {1}),
      ];

  @override
  Future<Category> createCategory(CreateCategoryRequest request) async {
    created.add(request);
    return _category(request.name);
  }

  @override
  Future<Category> updateCategory(String id, UpdateCategoryRequest request) async {
    updated[id] = request;
    return _category(id);
  }

  @override
  Future<void> mergeCategory(String id, String targetId) async {
    merged.add('$id > $targetId');
    categories = categories.where((c) => c.id != id).toList();
  }

  @override
  Future<void> deleteCategory(String id) async {
    if (deleteFailure case final f?) throw f;
    categories = categories.where((c) => c.id != id).toList();
  }
}

class _NoPath extends PathProxy {
  @override
  void moveTo(double x, double y) {}
  @override
  void lineTo(double x, double y) {}
  @override
  void cubicTo(double x1, double y1, double x2, double y2, double x3, double y3) {}
  @override
  void close() {}
}

class _Transactions implements TransactionRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => invocation.memberName == #getTransactions
      ? Future.value([
          Transaction(
            id: 't',
            walletId: 'w',
            categoryId: 'Của tôi',
            description: '',
            amount: 1,
            type: TransactionType.expense,
            transactionDate: DateTime(2026),
            createdAt: DateTime(2026),
          ),
        ])
      : super.noSuchMethod(invocation);
}

class _Budgets implements BudgetRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => invocation.memberName == #getBudgets
      ? Future.value(<Budget>[])
      : super.noSuchMethod(invocation);
}

void main() {
  late FakePlanLimits limits;
  late _FakeRepository repository;

  setUp(() async {
    await registerCategorySort();
    repository = _FakeRepository();
    sl.registerSingleton<CategoryRepository>(repository);
    limits = FakePlanLimits.premium();
    sl.registerSingleton<PlanLimitsStore>(limits);
    sl.registerFactory<CategoryCubit>(() => CategoryCubit(repository));
  });

  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: page,
    ));
    await tester.pumpAndSettle();
  }

  // Thanh tiêu đề cũng có nút ba chấm, nên phải tìm đúng nút trong dòng của danh mục.
  Finder rowMenu(String name) => find.descendant(
        of: find.widgetWithText(ListTile, name),
        matching: find.byIcon(Icons.more_vert),
      );

  testWidgets('đổi khoản chi/khoản thu trong nút ba chấm', (tester) async {
    await pump(tester, const CategoryListPage());
    expect(find.text('Khoản chi'), findsOneWidget, reason: 'ghi dưới tiêu đề');
    expect(find.text('Khoản thu'), findsNothing);

    await tester.tap(find.byTooltip('Tuỳ chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Khoản thu'));
    await tester.pumpAndSettle();

    expect(find.text('Khoản thu'), findsOneWidget);
    expect(find.text('Của tôi'), findsNothing, reason: 'là khoản chi');
  });

  test('icon nào cũng vẽ được, tên lạ thì về hình mặc định', () {
    for (final MapEntry(key: name, value: art) in categoryIconArt.entries) {
      for (final layer in art.layers) {
        expect(() => writeSvgPathDataToPath(layer.d, _NoPath()), returnsNormally, reason: name);
      }
    }
    expect(categoryIconColor('không có'), categoryIconColor('category'));
  });

  testWidgets('gõ tên thì đoán icon, tự chọn rồi thì thôi đoán, màu theo icon', (tester) async {
    await pump(tester, const CategoryFormPage());
    String? shown() => tester
        .widget<CategoryIconTile>(
          find.descendant(of: find.byTooltip('Chọn biểu tượng'), matching: find.byType(CategoryIconTile)),
        )
        .icon;

    expect(shown(), 'star');
    await tester.enterText(find.byType(TextField), 'Trà sữa');
    await tester.pump();
    expect(shown(), 'coffee');

    await tester.tap(find.byTooltip('Chọn biểu tượng'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('icon-cake')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Xăng xe');
    await tester.pump();
    expect(shown(), 'cake');

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(repository.created.single.icon, 'cake');
    expect(repository.created.single.color, categoryIconColor('cake'));
  });

  testWidgets('tạo khoản chi gửi đúng loại và nhóm', (tester) async {
    await pump(tester, const CategoryFormPage());

    await tester.enterText(find.byType(TextField), '  Thú cưng ');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    final request = repository.created.single;
    expect(request.name, 'Thú cưng');
    expect(request.transactionType, 2);
    expect(request.categoryGroupId, 'g-chi', reason: 'nhóm chỉ có khoản thu không hợp');
  });

  testWidgets('gói miễn phí: không tạo được danh mục chi, vẫn tạo được danh mục thu', (tester) async {
    limits.current = PlanLimits.free;
    await pump(tester, const CategoryFormPage());

    await tester.enterText(find.byType(TextField), 'Thú cưng');
    await tester.pump();
    expect(find.textContaining('Gói miễn phí'), findsOneWidget);
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(repository.created, isEmpty);

    await tester.tap(find.text('Khoản thu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gói miễn phí'), findsNothing);
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(repository.created.single.transactionType, 1);
  });

  testWidgets('danh mục có sẵn chỉ chọn được ví dùng nó, không sửa hay xoá được', (tester) async {
    await pump(tester, const CategoryListPage());

    expect(find.text('Có sẵn'), findsNWidgets(2), reason: 'tên danh mục và ghi chú bên dưới');
    expect(rowMenu('Của tôi'), findsOneWidget);

    await tester.tap(rowMenu('Có sẵn'));
    await tester.pumpAndSettle();
    expect(find.text('Dùng ở ví nào'), findsOneWidget);
    for (final action in ['Sửa', 'Xoá', 'Gộp vào danh mục khác', 'Ẩn']) {
      expect(find.text(action), findsNothing);
    }
  });

  testWidgets('gộp: nói trước số giao dịch sẽ chuyển, huỷ thì không làm gì', (tester) async {
    sl.registerSingleton<TransactionRepository>(_Transactions());
    sl.registerSingleton<BudgetRepository>(_Budgets());
    await pump(tester, const CategoryListPage());

    Future<void> choose(String answer) async {
      await tester.tap(rowMenu('Của tôi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gộp vào danh mục khác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Có sẵn'));
      await tester.pumpAndSettle();
      expect(find.text('Gộp Của tôi vào Có sẵn?'), findsOneWidget);
      expect(find.textContaining('1 giao dịch chuyển sang Có sẵn.'), findsOneWidget);
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
    }

    await choose('Huỷ');
    expect(repository.merged, isEmpty);
    await choose('Gộp');
    expect(repository.merged, ['Của tôi > Có sẵn']);
    expect(find.text('Của tôi'), findsNothing);
  });

  testWidgets('xoá không được vì đang dùng thì mời ẩn đi', (tester) async {
    repository.deleteFailure =
        const AppException('Danh mục đang được dùng', code: 'INVALID_OPERATION');
    await pump(tester, const CategoryListPage());

    await tester.tap(rowMenu('Của tôi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá'));
    await tester.pumpAndSettle();

    expect(find.text('Danh mục đang được dùng'), findsOneWidget);
    await tester.tap(find.text('Ẩn'));
    await tester.pumpAndSettle();

    expect(repository.updated['Của tôi']?.toJson(), {'isActive': false});
  });

  final withHidden = [_category('Đang hiện'), _category('Bị ẩn', isActive: false)];

  testWidgets('màn chọn không hiện danh mục đã ẩn', (tester) async {
    await pump(tester, CategoryPickerPage(categories: withHidden));

    expect(find.text('Đang hiện'), findsOneWidget);
    expect(find.text('Bị ẩn'), findsNothing);
  });

  testWidgets('báo cáo vẫn chọn được danh mục đã ẩn vì lịch sử còn đó', (tester) async {
    await pump(tester, CategoryPickerPage(categories: withHidden, allowCreate: false));

    expect(find.text('Bị ẩn'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNothing);
  });

  testWidgets('tạo ngay trong màn chọn thì chọn luôn danh mục đó', (tester) async {
    Category? picked;
    await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await Navigator.push<Category>(
            context,
            MaterialPageRoute(builder: (_) => CategoryPickerPage(categories: withHidden)),
          ),
          child: const Text('mở'),
        ),
      ),
    );

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Mới');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(picked?.name, 'Mới');
  });

  group('danh mục cha', () {
    Category child(String id, String parent) => Category(
          id: id, name: id, icon: 'star', color: '#2563EB', groupName: 'Sinh hoạt', //
          parentCategoryId: parent, parentCategoryName: parent, isSystem: false,
        );

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('tạo danh mục con gửi kèm cha, danh mục con không được chọn làm cha', (tester) async {
      repository.categories = [_category('Ăn uống', isSystem: true), child('Ăn sáng', 'Ăn uống')];
      await pump(tester, const CategoryFormPage());

      await tester.enterText(find.byType(TextField), 'Ăn trưa');
      await tap(tester, find.text('Danh mục cha'));
      expect(find.text('Ăn sáng'), findsNothing);
      await tap(tester, find.text('Ăn uống'));
      await tap(tester, find.text('Lưu'));

      final request = repository.created.single;
      expect(request.parentCategoryId, 'Ăn uống');
      expect(request.categoryGroupId, 'g-chi');
    });

    testWidgets('sửa: không đụng tới cha thì không gửi', (tester) async {
      final lunch = child('Ăn trưa', 'Ăn uống');
      repository.categories = [_category('Ăn uống', isSystem: true), lunch];

      await pump(tester, CategoryFormPage(existing: lunch));
      await tap(tester, find.text('Lưu'));
      expect(repository.updated['Ăn trưa']!.parentCategoryId, isNull);
    });

    testWidgets('sửa: bỏ cha thì gửi giá trị rỗng', (tester) async {
      final lunch = child('Ăn trưa', 'Ăn uống');
      repository.categories = [_category('Ăn uống', isSystem: true), lunch];

      await pump(tester, CategoryFormPage(existing: lunch));
      await tap(tester, find.text('Danh mục cha'));
      await tap(tester, find.text('Không có'));
      await tap(tester, find.text('Lưu'));
      expect(repository.updated['Ăn trưa']!.parentCategoryId, UpdateCategoryRequest.noParent);
    });

    testWidgets('danh mục đang có con thì không chuyển vào danh mục khác', (tester) async {
      final mine = _category('Của tôi');
      repository.categories = [_category('Ăn uống', isSystem: true), mine, child('Con', 'Của tôi')];
      await pump(tester, CategoryFormPage(existing: mine));

      expect(find.text('Danh mục cha'), findsNothing);
    });
  });
}
