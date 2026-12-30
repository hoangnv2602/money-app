import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/transaction/presentation/widgets/quick_category_row.dart';
import 'package:money_app/l10n/app_localizations.dart';

Category _category(String id) =>
    Category(id: id, name: id, icon: '', color: '#000000', type: 2);

void main() {
  Future<void> pump(
    WidgetTester tester, {
    Category? selected,
    ValueChanged<Category>? onSelected,
    VoidCallback? onMore,
  }) =>
      tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: QuickCategoryRow(
            categories: ['a', 'b', 'c', 'd'].map(_category).toList(),
            selected: selected,
            onSelected: onSelected ?? (_) {},
            onMore: onMore ?? () {},
          ),
        ),
      ));

  testWidgets('danh mục đã chọn nằm ngoài nhóm hay dùng vẫn phải hiện', (tester) async {
    await pump(tester, selected: _category('hiếm'));

    expect(find.text('hiếm'), findsOneWidget);
    expect(find.text('d'), findsNothing, reason: 'nhường chỗ để hàng không dài ra');
    expect(find.text('Khác'), findsOneWidget);
  });

  testWidgets('chạm để chọn, chạm "Khác" để mở danh sách đầy đủ', (tester) async {
    Category? picked;
    var more = false;
    await pump(tester, onSelected: (c) => picked = c, onMore: () => more = true);

    await tester.tap(find.text('b'));
    await tester.tap(find.text('Khác'));

    expect(picked?.id, 'b');
    expect(more, isTrue);
  });
}
