import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/transaction/presentation/widgets/amount_field.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    GetIt.instance.registerSingleton(MoneyFormatCubit(prefs));
  });
  tearDown(GetIt.instance.reset);

  testWidgets('bàn phím mở làm vùng cuộn thấp đi thì ô số tiền vẫn nhìn thấy', (tester) async {
    Widget form({required bool open}) => MaterialApp(
          home: Scaffold(
            body: Column(children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(children: [
                    const SizedBox(height: 150),
                    AmountField(
                      label: 'Số tiền',
                      expression: '5000',
                      currency: 'VND',
                      isOpen: open,
                      onTap: () {},
                    ),
                    const SizedBox(height: 600),
                  ]),
                ),
              ),
              if (open) const SizedBox(key: Key('keypad'), height: 450),
            ]),
          ),
        );

    await tester.pumpWidget(form(open: false));
    await tester.pumpWidget(form(open: true));
    await tester.pump();

    final keypadTop = tester.getTopLeft(find.byKey(const Key('keypad'))).dy;
    expect(tester.getRect(find.text('5.000')).bottom, lessThanOrEqualTo(keypadTop));
  });
}
