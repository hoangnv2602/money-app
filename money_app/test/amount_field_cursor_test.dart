import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/features/transaction/presentation/widgets/amount_field.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(await SharedPreferences.getInstance()));
  });

  tearDown(() => sl.reset());

  Widget field(String expression, {bool isOpen = true, bool still = false}) => MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Scaffold(
            body: AmountField(
              prominent: true,
              label: 'Số tiền',
              expression: expression,
              currency: 'VND',
              isOpen: isOpen,
              onTap: () {},
            ),
          ),
        ),
      );

  final cursor = find.byKey(const ValueKey('amount-cursor'));
  double opacity(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(find.ancestor(of: cursor, matching: find.byType(AnimatedOpacity)))
      .opacity;

  testWidgets('con trỏ nhấp nháy khi đang mở, gõ phím thì hiện lại ngay', (tester) async {
    await tester.pumpWidget(field('5'));
    expect(opacity(tester), 1);

    await tester.pump(const Duration(milliseconds: 510));
    expect(opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacity(tester), 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacity(tester), 0);

    await tester.pumpWidget(field('50'));
    expect(opacity(tester), 1);

    await tester.pumpWidget(field('50', isOpen: false));
    expect(cursor, findsNothing);
  });

  testWidgets('máy tắt hiệu ứng chuyển động thì con trỏ đứng yên', (tester) async {
    await tester.pumpWidget(field('5', still: true));
    await tester.pump(const Duration(milliseconds: 600));
    expect(opacity(tester), 1);
  });
}
