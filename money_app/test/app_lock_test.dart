import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/widgets/app_logo.dart';
import 'package:money_app/core/constants/app_constants.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/features/app_lock/data/app_lock_store.dart';
import 'package:money_app/features/app_lock/data/biometric_auth.dart';
import 'package:money_app/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:money_app/features/app_lock/presentation/pages/app_lock_page.dart';
import 'package:money_app/features/app_lock/presentation/pages/lock_screen.dart';
import 'package:money_app/features/app_lock/presentation/widgets/app_lock_gate.dart';
import 'package:money_app/l10n/app_localizations.dart';

class _FakeBiometric implements BiometricAuth {
  bool available = true;
  bool passes = false;
  int asked = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate({
    required String title,
    required String reason,
    required String cancel,
  }) async {
    asked++;
    return passes;
  }
}

void main() {
  const pin = '294617';
  const storage = FlutterSecureStorage();

  late _FakeBiometric biometric;
  late DateTime now;

  AppLockCubit newCubit() => AppLockCubit(AppLockStore(storage), biometric, now: () => now);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({StorageKeys.authToken: 'token'});
    biometric = _FakeBiometric();
    now = DateTime.now();
  });

  group('khoá', () {
    test('chưa đặt mã thì không khoá; đặt rồi thì mở lại app là khoá', () async {
      final first = newCubit();
      await first.load();
      expect(first.state, const AppLockState());

      await first.enable(pin);
      expect(first.state.locked, isFalse);

      final reopened = newCubit();
      await reopened.load();
      expect(reopened.state.locked, isTrue);
      expect(await reopened.tryPin('000000'), isFalse);
      expect(reopened.state.locked, isTrue);
      expect(await reopened.tryPin(pin), isTrue);
      expect(reopened.state.locked, isFalse);
    });

    test('mã PIN không nằm nguyên dạng trong máy', () async {
      await newCubit().enable(pin);
      expect((await storage.readAll()).values.join(), isNot(contains(pin)));
    });

    test('phiên đã hết thì không khoá màn đăng nhập', () async {
      await newCubit().enable(pin);
      await storage.delete(key: StorageKeys.authToken);

      final reopened = newCubit();
      await reopened.load();
      expect((reopened.state.enabled, reopened.state.locked), (true, false));
    });

    test('rời app dưới 30 giây thì thôi, từ 30 giây hoặc đồng hồ bị chỉnh lùi thì khoá', () async {
      final cubit = newCubit();
      await cubit.enable(pin);

      cubit.onHidden();
      now = now.add(const Duration(seconds: 29));
      cubit.onResumed();
      expect(cubit.state.locked, isFalse);

      cubit.onHidden();
      now = now.add(const Duration(seconds: 20));
      cubit.onHidden();
      now = now.add(const Duration(seconds: 10));
      cubit.onResumed();
      expect(cubit.state.locked, isTrue);

      await cubit.tryPin(pin);
      cubit.onHidden();
      now = now.subtract(const Duration(hours: 1));
      cubit.onResumed();
      expect(cubit.state.locked, isTrue);
    });

    test('sai 5 lần thì phải chờ, tắt app mở lại vẫn phải chờ, sai tiếp thì chờ lâu hơn', () async {
      await newCubit().enable(pin);
      var cubit = newCubit();
      await cubit.load();
      for (var i = 0; i < 4; i++) {
        await cubit.tryPin('111222');
      }
      expect(cubit.state.retryAt, isNull);
      await cubit.tryPin('111222');
      expect(cubit.state.retryAt, now.add(const Duration(seconds: 30)));

      cubit = newCubit();
      await cubit.load();
      expect(await cubit.tryPin(pin), isFalse, reason: 'đang chờ thì mã đúng cũng chưa được');

      now = now.add(const Duration(seconds: 31));
      await cubit.tryPin('111222');
      expect(cubit.state.retryAt, now.add(const Duration(seconds: 60)));

      now = now.add(const Duration(seconds: 61));
      expect(await cubit.tryPin(pin), isTrue);
      expect(cubit.state.retryAt, isNull);
    });

    test('đăng xuất thì xoá sạch mã, vân tay và số lần sai', () async {
      final cubit = newCubit();
      await cubit.enable(pin);
      await cubit.setBiometric(true, (_) async => true);
      await cubit.tryPin('111222');

      await cubit.disable();

      expect(await storage.readAll(), {StorageKeys.authToken: 'token'});
    });

    test('vân tay phải thử được mới bật', () async {
      final cubit = newCubit();
      await cubit.enable(pin);
      await cubit.setBiometric(true, (_) async => false);
      expect(cubit.state.biometric, isFalse);
      await cubit.setBiometric(true, (_) async => true);
      expect(cubit.state.biometric, isTrue);
    });
  });

  group('màn hình', () {
    late AppLockCubit cubit;
    var forgot = 0;

    Future<void> type(WidgetTester tester, String digits) async {
      for (final digit in digits.split('')) {
        await tester.tap(find.text(digit).last);
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    Future<void> open(WidgetTester tester, {bool locked = true, bool useBiometric = false}) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      forgot = 0;

      final setup = newCubit();
      if (locked) {
        await setup.enable(pin);
        if (useBiometric) await setup.setBiometric(true, (_) async => true);
      }
      cubit = newCubit();
      await cubit.load();
      sl.registerSingleton<AppLockCubit>(cubit);
      addTearDown(sl.reset);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) =>
              AppLockGate(onForgotPin: () async => forgot++, child: child!),
          home: const AppLockPage(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('sai thì báo, đúng thì vào', (tester) async {
      await open(tester);
      expect(find.byType(LockScreen), findsOneWidget);

      await type(tester, '111222');
      expect(find.text('Mã PIN không đúng'), findsOneWidget);

      await type(tester, pin);
      expect(find.byType(LockScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('nút quay lại không đóng được màn bên dưới', (tester) async {
      await open(tester);
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
        call,
      ) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(calls, contains('SystemNavigator.pop'));
      expect(find.byType(LockScreen), findsOneWidget);
    });

    testWidgets('vân tay hỏi ngay khi mở, huỷ thì vẫn khoá và bấm hỏi lại được', (tester) async {
      await open(tester, useBiometric: true);
      expect(biometric.asked, 1);
      expect(find.byType(LockScreen), findsOneWidget);

      biometric.passes = true;
      await tester.tap(find.byIcon(Icons.fingerprint).last);
      await tester.pumpAndSettle();
      expect(find.byType(LockScreen), findsNothing);
    });

    testWidgets('quên mã thì hỏi lại trước khi đăng xuất', (tester) async {
      await open(tester);
      await tester.tap(find.text('Quên mã PIN'));
      await tester.pumpAndSettle();
      expect(forgot, 0);

      await tester.tap(find.text('Đăng xuất'));
      await tester.pump();
      expect(forgot, 1);
    });

    testWidgets('bật: chặn mã dễ đoán, nhập lại lệch thì làm lại, khớp thì bật; tắt phải nhập mã', (
      tester,
    ) async {
      await open(tester, locked: false);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      await type(tester, '123456');
      expect(find.textContaining('quá dễ đoán'), findsOneWidget);

      await type(tester, pin);
      expect(find.text('Nhập lại mã PIN'), findsOneWidget);
      await type(tester, '111222');
      expect(find.textContaining('không giống nhau'), findsOneWidget);

      await type(tester, pin);
      await type(tester, pin);
      expect(cubit.state.enabled, isTrue);
      expect(find.text('Đổi mã PIN'), findsOneWidget);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(cubit.state.enabled, isTrue);
      await type(tester, pin);
      expect(cubit.state.enabled, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('đặt được mã 4 số, màn khoá chỉ chờ đủ 4 số', (tester) async {
      await open(tester, locked: false);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dùng mã 4 số'));
      await tester.pumpAndSettle();
      expect(find.text('Dùng mã 6 số'), findsOneWidget);

      await type(tester, '1234');
      expect(find.textContaining('quá dễ đoán'), findsOneWidget);
      await type(tester, '2946');
      expect(find.text('Dùng mã 6 số'), findsNothing);
      await type(tester, '2946');
      expect(cubit.state.enabled, isTrue);

      final reopened = newCubit();
      await reopened.load();
      expect(reopened.pinLength, 4);
      expect(await reopened.tryPin('2946'), isTrue);
      expect(tester.takeException(), isNull);
    });

    test('mã 6 số đặt từ bản cũ vẫn mở được', () async {
      await newCubit().enable(pin);
      final saved = (await storage.read(key: StorageKeys.appLockPin))!.split(':');
      await storage.write(key: StorageKeys.appLockPin, value: '${saved[0]}:${saved[1]}');

      final reopened = newCubit();
      await reopened.load();
      expect(reopened.pinLength, 6);
      expect(await reopened.tryPin(pin), isTrue);
    });

    testWidgets('app bị che khi rời đi trên điện thoại', (tester) async {
      await open(tester);
      await type(tester, pin);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.byType(AppLogo), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.byType(AppLogo), findsNothing);
    });
  });
}
