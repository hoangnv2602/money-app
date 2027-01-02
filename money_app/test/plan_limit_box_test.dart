import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:money_app/core/widgets/form_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

void main() {
  testWidgets('hết hạn mức gói thì form có lối sang màn gói', (tester) async {
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const FormPage(
          title: 'Thêm',
          onSave: null,
          planLimit: 'Cần gói Premium',
          error: 'Lỗi cũ',
          children: [],
        ),
      ),
      GoRoute(path: '/subscriptions', builder: (_, _) => const Text('màn gói')),
    ]);
    await tester.pumpWidget(MaterialApp.router(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Cần gói Premium'), findsOneWidget);
    expect(find.text('Lỗi cũ'), findsNothing);

    await tester.tap(find.text('Xem các gói'));
    await tester.pumpAndSettle();
    expect(find.text('màn gói'), findsOneWidget);
  });
}
