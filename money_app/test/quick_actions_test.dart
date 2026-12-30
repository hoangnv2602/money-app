import 'package:flutter/material.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/home/presentation/widgets/quick_actions.dart';

/// Bốn nút thao tác nhanh trước đây không gắn callback nào — bấm vào không có gì xảy ra.
/// Test này giữ cho chuyện đó không tái diễn.
void main() {
  Future<void> pumpActions(
    WidgetTester tester,
    List<String> tapped,
  ) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: QuickActions(
          onAddTransaction: () => tapped.add('ghi-chep'),
          onGoals: () => tapped.add('muc-tieu'),
          onReminders: () => tapped.add('nhac-nho'),
          onSubscription: () => tapped.add('goi-pro'),
        ),
      ),
    ));
  }

  testWidgets('mỗi nút gọi đúng hành động của nó', (tester) async {
    final tapped = <String>[];
    await pumpActions(tester, tapped);

    for (final label in ['Ghi chép', 'Mục tiêu', 'Nhắc nhở', 'Gói Pro']) {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    expect(tapped, ['ghi-chep', 'muc-tieu', 'nhac-nho', 'goi-pro']);
  });

  testWidgets('nhãn viết tiếng Việt', (tester) async {
    await pumpActions(tester, []);

    // Bản cũ hiện "Wallets", "Categories", "Pro" giữa một màn hình tiếng Việt.
    for (final english in ['Wallets', 'Categories', 'Pro']) {
      expect(find.text(english), findsNothing);
    }

    expect(find.text('Thao tác nhanh'), findsOneWidget);
  });
}
