import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/widgets/legal_links.dart';
import 'package:money_app/l10n/app_localizations.dart';

void main() {
  test('mở đúng trang và đúng thứ tiếng', () {
    const web = 'https://example.com';
    expect(legalUri(LegalDocument.privacy, 'vi', webUrl: web).toString(), '$web/privacy?lang=vi');
    // Thứ tiếng khác xem bản tiếng Anh.
    expect(legalUri(LegalDocument.terms, 'ja', webUrl: web).toString(), '$web/terms?lang=en');
  });

  testWidgets('câu đồng ý và hai đường dẫn vừa màn hình nhỏ', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: RegisterAgreement()),
    ));
    expect(
      find.textContaining('den Nutzungsbedingungen und der Datenschutzerklärung zu.', findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('mọi thứ tiếng đều đánh dấu đủ hai văn bản', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final text = lookupAppLocalizations(locale).registerAgreement;
      expect(RegExp(r'\[[^\[\]]+\]').allMatches(text), hasLength(2), reason: '$locale: $text');
    }
  });
}
