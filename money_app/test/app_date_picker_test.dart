import 'package:flutter/material.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/core/widgets/app_date_picker.dart';

void main() {
  setUpAll(() => initializeDateFormatting('vi'));

  // AppDatePickerDialog đọc sl<WeekStartCubit>() để biết ngày đầu tuần — cần đăng ký
  // trước mỗi test, không thì mở lịch là ném lỗi "not registered".
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sl.registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance);
    await sl.isReady<SharedPreferences>();
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
  });

  tearDown(() => sl.reset());

  /// Mở lịch và trả về ngày người dùng chọn.
  Future<DateTime?> open(
    WidgetTester tester, {
    required DateTime initial,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    DateTime? result;

    await tester.pumpWidget(MaterialApp(
      // Chuỗi kỳ vọng trong các test này là tên tháng viết tắt tiếng Việt ("thg 8
      // 2026") — không khai rõ locale thì môi trường test mặc định 'en', đổi hẳn sang
      // tên tháng tiếng Anh và làm sai lệch mọi so khớp text bên dưới. `supportedLocales`
      // phải liệt kê 'vi', không thì MaterialApp coi locale yêu cầu không hợp lệ và tự
      // rơi về mặc định 'en' bất kể `locale:` đặt là gì.
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                result = await showAppDatePicker(
                  context: context,
                  initialDate: initial,
                  firstDate: firstDate,
                  lastDate: lastDate,
                );
              },
              child: const Text('mở lịch'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở lịch'));
    await tester.pumpAndSettle();

    return result;
  }

  testWidgets('tuần bắt đầu từ Thứ 2, không phải Chủ Nhật', (tester) async {
    await open(tester, initial: DateTime(2026, 8, 16));

    final labels = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .where((t) => t != null && (t.startsWith('Thứ') || t == 'CN'))
        .toList();

    expect(labels.first, 'Thứ 2');
    expect(labels.take(7).last, 'CN');
  });

  testWidgets('hiện đúng tháng của ngày đang chọn', (tester) async {
    await open(tester, initial: DateTime(2026, 8, 16));

    expect(find.text('thg 8 2026'), findsOneWidget);
  });

  testWidgets('mũi tên đổi tháng', (tester) async {
    await open(tester, initial: DateTime(2026, 8, 16));

    await tester.tap(find.byIcon(Icons.chevron_left).first);
    await tester.pumpAndSettle();
    expect(find.text('thg 7 2026'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pumpAndSettle();
    expect(find.text('thg 9 2026'), findsOneWidget);
  });

  testWidgets('chạm nhãn tháng thì mở bảng chọn tháng', (tester) async {
    await open(tester, initial: DateTime(2026, 8, 16));

    await tester.tap(find.text('thg 8 2026'));
    await tester.pumpAndSettle();

    expect(find.text('2026'), findsOneWidget);
    expect(find.text('thg 12'), findsOneWidget);

    await tester.tap(find.text('thg 3'));
    await tester.pumpAndSettle();

    expect(find.text('thg 3 2026'), findsOneWidget);
  });

  testWidgets('chọn một ngày thì trả về đúng ngày đó', (tester) async {
    DateTime? picked;

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                picked = await showAppDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 16),
                );
              },
              child: const Text('mở lịch'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở lịch'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('23'));
    await tester.pumpAndSettle();

    expect(picked, DateTime(2026, 8, 23));
  });

  testWidgets('bấm Huỷ thì không chọn gì', (tester) async {
    final result = await open(tester, initial: DateTime(2026, 8, 16));
    expect(result, isNull);

    expect(
      find.ancestor(of: find.text('Huỷ'), matching: find.byType(InkWell)),
      findsOneWidget,
      reason: 'Huỷ phải là nút bấm được, không phải chữ trần',
    );

    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();

    expect(find.byType(AppDatePickerDialog), findsNothing);
  });

  /// Ngày ngoài phạm vi cho phép phải bấm không ăn, nếu không người dùng chọn được một
  /// ngày mà màn hình gọi tới sẽ từ chối.
  testWidgets('ngày ngoài phạm vi không bấm được', (tester) async {
    DateTime? picked;

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                picked = await showAppDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 16),
                  firstDate: DateTime(2026, 8, 10),
                );
              },
              child: const Text('mở lịch'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở lịch'));
    await tester.pumpAndSettle();

    // "5" xuất hiện hai lần: 5/8 và 5/9 ở hàng cuối; lấy cái đầu là ngày bị chặn.
    await tester.tap(find.text('5').first);
    await tester.pumpAndSettle();

    expect(find.byType(AppDatePickerDialog), findsOneWidget,
        reason: 'lịch phải còn mở vì ngày đó nằm ngoài phạm vi');
    expect(picked, isNull);
  });

  testWidgets('luôn đủ sáu hàng để lịch không nhảy chiều cao khi đổi tháng',
      (tester) async {
    await open(tester, initial: DateTime(2026, 2, 1));

    final height = tester.getSize(find.byType(AppDatePickerDialog)).height;

    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(AppDatePickerDialog)).height, height);
  });
}
