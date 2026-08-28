import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/widgets/note_editor_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

void main() {
  Future<String?> open(WidgetTester tester, String initial) async {
    String? result;

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                result = await showNoteEditor(context, initialText: initial);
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

  testWidgets('có tiêu đề và gợi ý nhập', (tester) async {
    await open(tester, '');

    expect(find.text('Ghi chú'), findsOneWidget);
    expect(find.text('Nhập ghi chú'), findsOneWidget);
  });

  testWidgets('điền sẵn nội dung cũ để sửa tiếp', (tester) async {
    await open(tester, 'Cà phê với khách');

    expect(find.text('Cà phê với khách'), findsOneWidget);
  });

  /// Màn này không có nút Lưu — quay lại chính là lưu.
  testWidgets('bấm mũi tên quay lại thì trả về nội dung vừa gõ', (tester) async {
    String? saved;

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                saved = await showNoteEditor(context, initialText: '');
              },
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Đi chợ tuần này');
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(saved, 'Đi chợ tuần này');
  });

  /// Vuốt cạnh màn hình để quay lại cũng phải lưu, không thì gõ xong vuốt về là mất
  /// trắng mà không có cảnh báo nào.
  testWidgets('quay lại bằng cử chỉ hệ thống cũng lưu', (tester) async {
    String? saved;

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                saved = await showNoteEditor(context, initialText: '');
              },
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Ghi bằng cử chỉ');

    // Đúng thứ hệ điều hành gửi khi người dùng vuốt cạnh màn hình.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(saved, 'Ghi bằng cử chỉ');
  });

  testWidgets('ô nhập cao hết màn hình để chạm đâu cũng gõ được', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await open(tester, '');

    final size = tester.getSize(find.byType(TextField));
    expect(size.height, greaterThan(400));
  });
}
