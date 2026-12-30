import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/utils/category_icons.dart';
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
  Future<void> deleteCategory(String id) async {
    if (deleteFailure case final f?) throw f;
    categories = categories.where((c) => c.id != id).toList();
  }
}

void main() {
  late _FakeRepository repository;

  setUp(() {
    repository = _FakeRepository();
    sl.registerSingleton<CategoryRepository>(repository);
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

  // Thanh tiêu đề cũng có nút ba chấm, nên phải tìm đúng nút trong danh sách.
  final rowMenu = find.descendant(
    of: find.byType(ListView),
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

  test('mọi icon cho chọn đều có hình riêng, không rơi về icon mặc định', () {
    for (final name in pickableCategoryIcons) {
      expect(categoryIcon(name), isNot(Icons.category_outlined), reason: name);
    }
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

  testWidgets('chỉ danh mục tự tạo mới có menu sửa/xoá', (tester) async {
    await pump(tester, const CategoryListPage());

    expect(find.text('Có sẵn'), findsNWidgets(2), reason: 'tiêu đề mục và tên danh mục');
    expect(rowMenu, findsOneWidget);
  });

  testWidgets('xoá không được vì đang dùng thì mời ẩn đi', (tester) async {
    repository.deleteFailure =
        const AppException('Danh mục đang được dùng', code: 'INVALID_OPERATION');
    await pump(tester, const CategoryListPage());

    await tester.tap(rowMenu);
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
}
