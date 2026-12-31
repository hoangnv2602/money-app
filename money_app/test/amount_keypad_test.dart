import 'package:flutter/material.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/features/transaction/presentation/widgets/amount_keypad.dart';

void main() {
  // `AmountKeypad.format`/`.suggestionsFor` đọc sl<MoneyFormatCubit>() qua
  // `AppMoneyFormat` — cần đăng ký trước mỗi test, không thì gọi là ném lỗi "not
  // registered".
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
  });

  tearDown(() => sl.reset());

  group('tính biểu thức', () {
    test('số thuần', () {
      expect(AmountKeypad.evaluate('50000'), 50000);
    });

    test('cộng trừ từ trái sang phải', () {
      expect(AmountKeypad.evaluate('45000+5000'), 50000);
      expect(AmountKeypad.evaluate('100000-30000-20000'), 50000);
    });

    /// Đây là chỗ dễ sai nhất nếu tính tuần tự từ trái sang phải.
    test('nhân chia làm trước cộng trừ', () {
      expect(AmountKeypad.evaluate('2×3+1'), 7);
      expect(AmountKeypad.evaluate('1+2×3'), 7);
      expect(AmountKeypad.evaluate('100000÷2+5000'), 55000);
    });

    test('đang gõ dở thì chưa ra số lạ', () {
      expect(AmountKeypad.evaluate(''), 0);
      expect(AmountKeypad.evaluate('50000+'), 50000);
    });

    test('chia cho 0 giữ nguyên vế trái thay vì ra vô cực', () {
      expect(AmountKeypad.evaluate('50000÷0'), 50000);
    });

    test('số thập phân', () {
      expect(AmountKeypad.evaluate('10.5+0.5'), 11);
    });
  });

  group('hiển thị', () {
    test('chèn dấu phân cách nghìn', () {
      expect(AmountKeypad.format('10000000'), '10.000.000');
    });

    test('giữ nguyên phép tính đang gõ', () {
      expect(AmountKeypad.format('45000+5000'), '45.000+5.000');
    });

    test('giữ dấu chấm đang gõ dở', () {
      expect(AmountKeypad.format('1000.'), '1.000.');
    });

    test('rỗng thì hiện 0', () {
      expect(AmountKeypad.format(''), '0');
    });
  });

  group('gợi ý số tiền', () {
    test('nhân thêm nghìn theo chữ số đang gõ', () {
      expect(AmountKeypad.suggestionsFor('60'), [60000, 600000, 6000000]);
    });

    test('không gợi ý khi đang gõ phép tính', () {
      expect(AmountKeypad.suggestionsFor('60+5'), isEmpty);
    });

    test('không gợi ý khi chưa gõ gì', () {
      expect(AmountKeypad.suggestionsFor(''), isEmpty);
    });

    test('bỏ các mức quá lớn', () {
      expect(AmountKeypad.suggestionsFor('50000'), [50000000, 500000000]);
    });
  });

  test('đang gõ số lẻ thì không gợi ý nhân nghìn', () {
    expect(AmountKeypad.suggestionsFor('12.5'), isEmpty);
  });

  test('chốt kết quả: ngoại tệ giữ số lẻ, tiền Việt thì không, bằng 0 là chưa nhập', () {
    expect(AmountKeypad.resolve('10÷4', currency: 'USD'), '2.50');
    expect(AmountKeypad.resolve('10÷4', currency: 'VND'), '3');
    expect(AmountKeypad.resolve('1÷3', currency: 'VND'), '');
  });

  group('bấm phím', () {
    testWidgets('gõ số rồi cộng, XONG trả về kết quả', (tester) async {
      var expression = '';

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AmountKeypad(
              expression: expression,
              currency: 'VND',
              onChanged: (value) => setState(() => expression = value),
              onDone: () {},
            ),
          ),
        ),
      ));

      for (final key in ['4', '5', '000', '+', '5', '000']) {
        await tester.tap(find.text(key));
        await tester.pump();
      }

      expect(expression, '45000+5000');
      expect(AmountKeypad.evaluate(expression), 50000);
    });

    testWidgets('chia tiền Việt ra số lẻ thì "=" làm tròn', (tester) async {
      var expression = '1000000÷3';

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AmountKeypad(
              expression: expression,
              currency: 'VND',
              onChanged: (value) => setState(() => expression = value),
              onDone: () {},
            ),
          ),
        ),
      ));

      await tester.tap(find.text('='));
      await tester.pump();
      expect(expression, '333333');
    });

    testWidgets('C xoá hết, phím lùi xoá một ký tự', (tester) async {
      var expression = '123';

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AmountKeypad(
              expression: expression,
              currency: 'VND',
              onChanged: (value) => setState(() => expression = value),
              onDone: () {},
            ),
          ),
        ),
      ));

      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.pump();
      expect(expression, '12');

      await tester.tap(find.text('C'));
      await tester.pump();
      expect(expression, '');
    });

    testWidgets('gõ hai dấu liên tiếp thì thay dấu, không xếp chồng', (tester) async {
      var expression = '';

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AmountKeypad(
              expression: expression,
              currency: 'VND',
              onChanged: (value) => setState(() => expression = value),
              onDone: () {},
            ),
          ),
        ),
      ));

      for (final key in ['5', '+', '-']) {
        await tester.tap(find.text(key));
        await tester.pump();
      }

      expect(expression, '5-');
    });

    testWidgets('chạm gợi ý thì thay luôn số đang gõ', (tester) async {
      var expression = '60';

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AmountKeypad(
              expression: expression,
              currency: 'VND',
              onChanged: (value) => setState(() => expression = value),
              onDone: () {},
            ),
          ),
        ),
      ));

      await tester.tap(find.text('60.000'));
      await tester.pump();

      expect(expression, '60000');
    });
  });
}
