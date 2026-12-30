import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/features/auth/domain/entities/email_verification.dart';
import 'package:money_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:money_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:money_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:money_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:money_app/features/auth/presentation/pages/verify_email_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

class _FakeAuthRepository implements AuthRepository {
  final List<String> resetRequests = [];
  final List<String> deletePasswords = [];
  final List<String> codes = [];
  int sent = 0;
  bool alreadyVerified = false;
  Object? failure;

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

void main() {
  late _FakeAuthRepository repository;
  late AuthCubit cubit;

  setUp(() {
    repository = _FakeAuthRepository();
    cubit = AuthCubit(repository);
    sl.registerSingleton<AuthRepository>(repository);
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
            onPressed: () async => result = await VerifyEmailPage.open(context, canSkip: true),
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

    testWidgets('mã sai thì ở lại và nói lý do; bấm Để sau thì chưa xác minh', (tester) async {
      await openVerify(tester);
      repository.failure = const AppException('Mã không đúng.');
      await tester.enterText(find.byType(TextField), '999999');
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Xác minh'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Mã không đúng.'), findsOneWidget);
      expect(result, isNull);

      await tester.tap(find.text('Để sau'));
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
}
