import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/theme/app_theme.dart';
import 'package:money_app/core/widgets/app_card.dart';

void main() {
  testWidgets('dòng trong thẻ hiện màu lúc chạm, cắt theo góc bo của thẻ', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.theme,
      home: Scaffold(
        body: AppCard(child: InkWell(onTap: () {}, child: const SizedBox(height: 60, width: 200))),
      ),
    ));
    final gesture = await tester.startGesture(tester.getCenter(find.byType(InkWell)));
    await tester.pump(const Duration(milliseconds: 300));

    final card = find.descendant(of: find.byType(AppCard), matching: find.byType(Material));
    expect(tester.widget<Material>(card).clipBehavior, Clip.antiAlias);
    // Lớp mực gần nhất là của chính thẻ, không phải của Scaffold nằm dưới nền thẻ.
    expect(Material.of(tester.element(find.byType(InkWell))), same(tester.renderObject(
      find.descendant(of: card, matching: find.byWidgetPredicate((w) => '${w.runtimeType}' == '_InkFeatures')),
    )));
    await gesture.up();
  });
}
