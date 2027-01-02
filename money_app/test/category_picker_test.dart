import 'package:flutter/material.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/widgets/category_glyph.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/presentation/pages/category_picker_page.dart';
import 'package:money_app/features/category/presentation/widgets/category_avatar.dart';
import 'support/category_sort.dart';

void main() {
  setUp(registerCategorySort);
  tearDown(() => sl.reset());

  const categories = [
    Category(
      id: 'c-1',
      name: 'Ăn uống',
      icon: 'restaurant',
      color: '#F97316',
      type: 2,
      groupName: 'Thiết yếu',
    ),
    Category(
      id: 'c-2',
      name: 'Cà phê',
      icon: 'coffee',
      color: '#A855F7',
      type: 2,
      groupName: 'Lối sống',
    ),
    Category(
      id: 'c-3',
      name: 'Lương',
      icon: 'work',
      color: '#22C55E',
      type: 1,
      groupName: 'Thu nhập',
    ),
    Category(
      id: 'c-4',
      name: 'Vay mượn',
      icon: 'handshake',
      color: '#F59E0B',
      type: 3,
      groupName: 'Lối sống',
    ),
  ];

  Future<Category?> pump(
    WidgetTester tester, {
    Category? selected,
    int initialTab = 0,
  }) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Category? result;

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                result = await Navigator.push<Category>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategoryPickerPage(
                      categories: categories,
                      selected: selected,
                      initialTab: initialTab,
                    ),
                  ),
                );
              },
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    return result;
  }

  testWidgets('có tiêu đề, ba tab và ô tìm kiếm', (tester) async {
    await pump(tester);

    expect(find.text('Chọn danh mục'), findsOneWidget);
    for (final tab in ['Khoản chi', 'Khoản thu', 'Vay/Nợ']) {
      expect(find.text(tab), findsOneWidget);
    }
    expect(find.text('Tìm kiếm'), findsOneWidget);
  });

  testWidgets('mỗi danh mục cha một thẻ, có nút tạo danh mục mới', (tester) async {
    await pump(tester);

    expect(find.text('Danh mục mới'), findsOneWidget);
    expect(find.text('Ăn uống'), findsOneWidget);
    expect(find.text('Cà phê'), findsOneWidget);
  });

  /// Danh mục thuộc về loại giao dịch; hiện lẫn lộn thì người dùng chọn được một danh
  /// mục mà server sẽ từ chối.
  testWidgets('mỗi tab chỉ hiện danh mục đúng loại', (tester) async {
    await pump(tester);

    expect(find.text('Lương'), findsNothing);

    await tester.tap(find.text('Khoản thu'));
    await tester.pumpAndSettle();

    expect(find.text('Lương'), findsOneWidget);
    expect(find.text('Ăn uống'), findsNothing);

    await tester.tap(find.text('Vay/Nợ'));
    await tester.pumpAndSettle();

    expect(find.text('Vay mượn'), findsOneWidget);
  });

  testWidgets('mở đúng tab của loại giao dịch đang chọn', (tester) async {
    await pump(tester, initialTab: 1);

    expect(find.text('Lương'), findsOneWidget);
  });

  testWidgets('tìm kiếm lọc theo tên danh mục', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), 'cà');
    await tester.pumpAndSettle();

    expect(find.text('Cà phê'), findsOneWidget);
    expect(find.text('Ăn uống'), findsNothing);
  });

  /// Gõ tên nhóm cũng phải ra: người dùng nhớ "thiết yếu" chứ không nhớ từng danh mục.
  testWidgets('tìm kiếm lọc được cả theo tên nhóm', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), 'thiết yếu');
    await tester.pumpAndSettle();

    expect(find.text('Ăn uống'), findsOneWidget);
    expect(find.text('Cà phê'), findsNothing);
  });

  testWidgets('không khớp gì thì nói rõ, không để màn hình trống', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();

    expect(find.textContaining('Không tìm thấy'), findsOneWidget);
  });

  testWidgets('chạm một danh mục thì trả về đúng danh mục đó', (tester) async {
    Category? picked;

    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                picked = await Navigator.push<Category>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoryPickerPage(categories: categories),
                  ),
                );
              },
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cà phê'));
    await tester.pumpAndSettle();

    expect(picked?.id, 'c-2');
  });

  testWidgets('danh mục đang chọn có dấu tích', (tester) async {
    await pump(tester, selected: categories[1]);

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  group('cha/con', () {
    const withHierarchy = [
      Category(
        id: 'p-1',
        name: 'Ăn uống',
        icon: 'restaurant',
        color: '#F97316',
        type: 2,
        groupName: 'Thiết yếu',
      ),
      Category(
        id: 'p-2',
        name: 'Ăn sáng',
        icon: 'free_breakfast',
        color: '#FB923C',
        type: 2,
        groupName: 'Thiết yếu',
        parentCategoryId: 'p-1',
        parentCategoryName: 'Ăn uống',
      ),
      Category(
        id: 'p-3',
        name: 'Nhà cửa',
        icon: 'home',
        color: '#EF4444',
        type: 2,
        groupName: 'Thiết yếu',
      ),
    ];

    Future<void> pumpHierarchy(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const CategoryPickerPage(categories: withHierarchy),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('danh mục con xếp ngay sau cha, trước danh mục khác', (tester) async {
      await pumpHierarchy(tester);

      // "Ăn sáng" (con) phải nằm giữa "Ăn uống" (cha) và "Nhà cửa" (một cha khác) —
      // không bị trộn lẫn thứ tự.
      final names = tester
          .widgetList<Text>(find.descendant(
            of: find.byType(CategoryPickerPage),
            matching: find.byType(Text),
          ))
          .map((t) => t.data)
          .where((name) => ['Ăn uống', 'Ăn sáng', 'Nhà cửa'].contains(name))
          .toList();

      expect(names, ['Ăn uống', 'Ăn sáng', 'Nhà cửa']);
    });

    testWidgets('danh mục con có icon nhỏ hơn và nằm dưới tên cha', (tester) async {
      await pumpHierarchy(tester);

      Size avatar(String icon) => tester.getSize(find.ancestor(
            of: find.byWidgetPredicate((w) => w is CategoryIconTile && w.icon == icon),
            matching: find.byType(CategoryAvatar),
          ));

      expect(avatar('free_breakfast').width, lessThan(avatar('restaurant').width));
      expect(tester.getTopLeft(find.text('Ăn sáng')).dy, greaterThan(tester.getBottomLeft(find.text('Ăn uống')).dy));
    });

    testWidgets('gõ tên cha ra cả con, gõ tên con thì con vẫn hiện một mình', (tester) async {
      await pumpHierarchy(tester);

      await tester.enterText(find.byType(TextField), 'ăn uống');
      await tester.pumpAndSettle();
      expect(find.text('Ăn sáng'), findsOneWidget);
      expect(find.text('Nhà cửa'), findsNothing);

      await tester.enterText(find.byType(TextField), 'sáng');
      await tester.pumpAndSettle();
      expect(find.text('Ăn sáng'), findsOneWidget);
      expect(find.text('Ăn uống'), findsNothing);
    });
  });
}
