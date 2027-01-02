import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/utils/category_icon_set.dart';
import 'package:money_app/core/widgets/app_icon_tile.dart';

void main() {
  // Màn nhập file từng hiện icon to bằng cả màn hình, đè lên chữ.
  testWidgets('icon trong danh sách bị kéo ngang vẫn vẽ đúng cỡ và nằm giữa', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(children: const [AppIconTile(AppIcon.importFile, size: 72)]),
      ),
    );

    final box = find.descendant(of: find.byType(AppIconTile), matching: find.byType(CustomPaint));
    expect(tester.getSize(box), const Size(800, 72));
    expect(box, paints..translate(x: 364, y: 0)..scale(x: 3)..circle(x: 12, y: 12, radius: 12));
  });
}
