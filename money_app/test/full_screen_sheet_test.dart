import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/widgets/full_screen_sheet.dart';

void main() {
  testWidgets('bảng trượt không đè lên thanh trạng thái', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 40)
      ..viewPadding = const FakeViewPadding(top: 40);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showFullScreenSheet<void>(
            context: context,
            builder: (_) => const Scaffold(key: Key('form')),
          ),
          child: const Text('mở'),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byKey(const Key('form'))).dy, 40);
  });
}
