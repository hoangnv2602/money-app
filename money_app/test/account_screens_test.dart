import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:money_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:money_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:money_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

class _FakeAuthRepository implements AuthRepository {
  final List<String> resetRequests = [];
  final List<String> deletePasswords = [];
  Object? failure;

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
