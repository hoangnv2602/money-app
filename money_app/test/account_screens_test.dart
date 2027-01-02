import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/widgets/form_card.dart';
import 'package:money_app/features/subscription/domain/entities/subscription.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_categories.dart';
import 'package:money_app/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:money_app/features/auth/domain/entities/email_verification.dart';
import 'package:money_app/features/auth/domain/entities/user.dart';
import 'package:money_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:money_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:money_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:money_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:money_app/features/auth/presentation/pages/login_page.dart';
import 'package:money_app/features/auth/presentation/pages/register_page.dart';
import 'package:money_app/features/auth/presentation/pages/verify_email_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

class _FakeAuthRepository implements AuthRepository {
  final List<String> resetRequests = [];
  final List<String> deletePasswords = [];
  final List<String> codes = [];
  int sent = 0;
  bool alreadyVerified = false;
  final List<String> registrations = [];
  final List<String> registrationCodes = [];
  Object? failure;

  @override
  Future<EmailVerification> sendRegistrationCode(String email) async {
    if (failure case final f?) throw f;
    registrationCodes.add(email);
    return EmailVerification(email: email, resendAfterSeconds: 2);
  }

  @override
  Future<String> register(String email, String password, String name, String code) async {
    if (failure case final f?) throw f;
    registrations.add('$email $name $code');
    return 'token';
  }

  @override
  Future<bool> isLoggedIn() async => registrations.isNotEmpty;

  @override
  Future<User?> getCurrentUser() async => const User(id: 'u', email: 'x', name: 'x');

  @override
  Future<User?> getCachedUser() async => null;

  @override
  Future<EmailVerification> sendEmailVerification() async {
    if (failure case final f?) throw f;
    sent++;
    return EmailVerification(
        email: 'a@test.local', alreadyVerified: alreadyVerified, resendAfterSeconds: 2);
  }

  @override
  Future<void> confirmEmail(String code) async {
    if (failure case final f?) throw f;
    codes.add(code);
  }

  @override
  Future<void> forgotPassword(String email) async {
    if (failure case final f?) throw f;
    resetRequests.add(email);
  }

  @override
  Future<void> deleteAccount(String password) async {
    if (failure case final f?) throw f;
    deletePasswords.add(password);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakePlans implements SubscriptionRepository {
  Subscription? active;

  @override
  Future<Subscription?> getSubscription({String category = SubscriptionCategories.app}) async =>
      active;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _FakeAuthRepository repository;
  late AuthCubit cubit;
  late _FakePlans plans;

  setUp(() {
    repository = _FakeAuthRepository();
    cubit = AuthCubit(repository);
    sl.registerSingleton<AuthRepository>(repository);
    sl.registerSingleton<SubscriptionRepository>(plans = _FakePlans());
  });

  tearDown(() async {
    await cubit.close();
    await sl.reset();
  });

  Future<void> pump(WidgetTester tester, Widget page) => tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider<AuthCubit>.value(value: cubit, child: page),
      ));

  testWidgets('quên mật khẩu: gửi đúng email rồi báo kiểm tra hộp thư', (tester) async {
    await pump(tester, const ForgotPasswordPage(initialEmail: 'a@test.local'));

    await tester.tap(find.text('Gửi liên kết'));
    await tester.pumpAndSettle();

    expect(repository.resetRequests, ['a@test.local']);
    expect(find.text('Kiểm tra hộp thư'), findsOneWidget);
  });

  testWidgets('quên mật khẩu: hỏng thì hiện lỗi, không báo là đã gửi', (tester) async {
    repository.failure = const AppException('Không có mạng');
    await pump(tester, const ForgotPasswordPage(initialEmail: 'a@test.local'));

    await tester.tap(find.text('Gửi liên kết'));
    await tester.pumpAndSettle();

    expect(find.text('Không có mạng'), findsOneWidget);
    expect(find.text('Kiểm tra hộp thư'), findsNothing);
  });

  group('xác minh email', () {
    bool? result;

    Future<void> openVerify(WidgetTester tester) async {
      result = null;
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await VerifyEmailPage.open(context),
            child: const Text('mở'),
          ),
        ),
      );
      await tester.tap(find.text('mở'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('tự gửi mã, nhập đủ 6 số mới bấm được, đúng thì xong', (tester) async {
      await openVerify(tester);
      expect(repository.sent, 1);
      expect(find.textContaining('a@test.local'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '12a34');
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Xác minh'));
      expect(repository.codes, isEmpty);

      await tester.enterText(find.byType(TextField), '012345');
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Xác minh'));
      await tester.pumpAndSettle();

      expect(repository.codes, ['012345']);
      expect(result, isTrue);
    });

    testWidgets('mã sai thì ở lại và nói lý do; quay ra thì chưa xác minh', (tester) async {
      await openVerify(tester);
      repository.failure = const AppException('Mã không đúng.');
      await tester.enterText(find.byType(TextField), '999999');
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Xác minh'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Mã không đúng.'), findsOneWidget);
      expect(result, isNull);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('không gửi được mã thì cho gửi lại ngay', (tester) async {
      repository.failure = const AppException('Chưa gửi được email.');
      await openVerify(tester);
      expect(find.text('Chưa gửi được email.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      repository.failure = null;
      await tester.tap(find.text('Gửi lại mã'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);
      expect(find.textContaining('Gửi lại mã sau'), findsOneWidget);
    });

    testWidgets('đã xác minh trên máy khác thì khỏi nhập mã', (tester) async {
      repository.alreadyVerified = true;
      await openVerify(tester);
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  });

  group('đăng ký', () {
    Future<void> openForm(WidgetTester tester, Widget page) async {
      sl.registerFactory<AuthCubit>(() => AuthCubit(repository));
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp.router(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (_, _) => page),
          GoRoute(path: '/main', builder: (_, _) => const Text('đã vào app')),
        ]),
      ));
      if (page is LoginPage) {
        await tester.tap(find.textContaining('Đăng ký'));
        await tester.pumpAndSettle();
      }
    }

    Future<void> fill(WidgetTester tester, String email) async {
      await tester.enterText(find.widgetWithText(FormTextField, 'Họ và tên'), 'Lan');
      await tester.enterText(find.widgetWithText(FormTextField, 'Email'), email);
      for (final label in ['Mật khẩu', 'Xác nhận mật khẩu']) {
        final field = find.widgetWithText(FormTextField, label);
        if (field.evaluate().isNotEmpty) await tester.enterText(field, 'mat-khau');
      }
      await tester.tap(find.widgetWithText(ElevatedButton, 'Tạo tài khoản'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> enterCode(WidgetTester tester, String code) async {
      await tester.enterText(find.byType(TextField).last, code);
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Xác minh'));
      await tester.pumpAndSettle();
    }

    for (final page in const [LoginPage(), RegisterPage()]) {
      testWidgets('$page: đúng mã mới tạo tài khoản rồi vào thẳng app', (tester) async {
        await openForm(tester, page);
        await fill(tester, ' lan@test.local ');
        expect(repository.registrationCodes, ['lan@test.local']);
        expect(repository.registrations, isEmpty);

        repository.failure = const AppException('Mã không đúng.');
        await enterCode(tester, '000000');
        expect(find.text('Mã không đúng.'), findsOneWidget);

        repository.failure = null;
        await enterCode(tester, '123456');
        expect(repository.registrations, ['lan@test.local Lan 123456']);
        expect(find.text('đã vào app'), findsOneWidget);
      });
    }

    testWidgets('đổi qua lại đăng nhập và đăng ký: chỉ mật khẩu bị che', (tester) async {
      bool hidden(String label) => tester
          .widget<EditableText>(find.descendant(
            of: find.widgetWithText(FormTextField, label),
            matching: find.byType(EditableText),
          ))
          .obscureText;

      await openForm(tester, const LoginPage());
      expect([for (final f in ['Họ và tên', 'Email', 'Mật khẩu']) hidden(f)], [false, false, true]);

      await tester.ensureVisible(find.text('Đã có tài khoản? Đăng nhập'));
      await tester.tap(find.text('Đã có tài khoản? Đăng nhập'));
      await tester.pumpAndSettle();
      expect([hidden('Email'), hidden('Mật khẩu')], [false, true]);
    });

    testWidgets('gõ nhầm email thì quay lại sửa, form còn nguyên, chưa có tài khoản nào',
        (tester) async {
      await openForm(tester, const LoginPage());
      await fill(tester, 'nham@test.local');
      await tester.tap(find.text('Sai email? Quay lại sửa'));
      await tester.pumpAndSettle();

      expect(repository.registrations, isEmpty);
      expect(find.text('Lan'), findsOneWidget);

      await fill(tester, 'dung@test.local');
      expect(repository.registrationCodes, ['nham@test.local', 'dung@test.local']);
      expect(find.textContaining('dung@test.local'), findsWidgets);
    });

    testWidgets('email đã có tài khoản thì báo ngay trên form', (tester) async {
      await openForm(tester, const LoginPage());
      repository.failure = const AppException('Email này đã có tài khoản.');
      await fill(tester, 'co-roi@test.local');

      expect(find.text('Email này đã có tài khoản.'), findsOneWidget);
      expect(find.text('Xác minh'), findsNothing);
    });
  });

  Future<void> tapDelete(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'mat-khau');
    await tester.pump();
    await tester.tap(find.text('Xoá vĩnh viễn'));
    await tester.pumpAndSettle();
  }

  testWidgets('xoá tài khoản: bấm Huỷ ở hộp xác nhận thì không xoá', (tester) async {
    await pump(tester, const DeleteAccountPage());
    await tapDelete(tester);

    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();

    expect(repository.deletePasswords, isEmpty);
  });

  testWidgets('xoá tài khoản: xác nhận xong thì về trạng thái chưa đăng nhập', (tester) async {
    await pump(tester, const DeleteAccountPage());
    await tapDelete(tester);

    await tester.tap(find.text('Xoá vĩnh viễn').last);
    await tester.pumpAndSettle();

    expect(repository.deletePasswords, ['mat-khau']);
    expect(cubit.state, isA<AuthUnauthenticated>());
  });

  testWidgets('xoá tài khoản: sai mật khẩu thì vẫn còn đăng nhập', (tester) async {
    repository.failure = const AppException('Mật khẩu không đúng.');
    await pump(tester, const DeleteAccountPage());
    await tapDelete(tester);

    await tester.tap(find.text('Xoá vĩnh viễn').last);
    await tester.pumpAndSettle();

    expect(find.text('Mật khẩu không đúng.'), findsOneWidget);
    expect(cubit.state, isNot(isA<AuthUnauthenticated>()));
  });

  testWidgets('đang có gói Google Play thì nhắc huỷ gói trước khi xoá tài khoản', (tester) async {
    plans.active = Subscription(
      id: 's',
      planId: 'p',
      planName: 'Premium tháng',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      amount: 49000,
      paymentMethod: 'GooglePlay',
      status: 'Active',
    );
    await pump(tester, const DeleteAccountPage());
    await tester.pump();

    expect(find.textContaining('không huỷ gói trên Google Play'), findsOneWidget);
  });
}
