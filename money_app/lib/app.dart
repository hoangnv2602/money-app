import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/locale/locale_cubit.dart';
import 'core/settings/theme_mode_cubit.dart';
import 'core/settings/week_start_cubit.dart';
import 'core/settings/money_format_cubit.dart';
import 'core/settings/date_format_cubit.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_router.dart';
import 'features/app_lock/presentation/widgets/app_lock_gate.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'l10n/app_localizations.dart';

class MoneyApp extends StatefulWidget {
  const MoneyApp({super.key});

  @override
  State<MoneyApp> createState() => _MoneyAppState();
}

class _MoneyAppState extends State<MoneyApp> with WidgetsBindingObserver {
  late final StreamSubscription<ThemeMode> _themeSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppTheme.apply(_wantedBrightness);
    _themeSub = sl<ThemeModeCubit>().stream.listen((_) => _syncTheme());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _themeSub.cancel();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _syncTheme();

  Brightness get _wantedBrightness => switch (sl<ThemeModeCubit>().state) {
        ThemeMode.light => Brightness.light,
        ThemeMode.dark => Brightness.dark,
        ThemeMode.system => WidgetsBinding.instance.platformDispatcher.platformBrightness,
      };

  /// Rời màn chính trước rồi mới đăng xuất: đăng xuất xong là hết khoá, làm ngược lại thì
  /// màn đang bị che lộ ra trong chốc lát.
  Future<void> _logoutFromLock() async {
    AppRouter.router.go('/login');
    await sl<AuthRepository>().logout();
  }

  void _syncTheme() {
    if (!mounted || AppTheme.brightness == _wantedBrightness) return;
    AppTheme.apply(_wantedBrightness);

    // Các màn đọc màu thẳng từ AppTheme chứ không qua Theme.of(context), nên đổi `theme`
    // của MaterialApp không khiến chúng dựng lại. Đánh dấu cả cây thay vì đổi key: đổi
    // key thì mất màn đang mở và mọi thứ đang nhập dở.
    void markDirty(Element element) {
      element.markNeedsBuild();
      element.visitChildren(markDirty);
    }

    markDirty(context as Element);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
        BlocProvider<WeekStartCubit>.value(value: sl<WeekStartCubit>()),
        BlocProvider<MoneyFormatCubit>.value(value: sl<MoneyFormatCubit>()),
        BlocProvider<DateFormatCubit>.value(value: sl<DateFormatCubit>()),
      ],
      // Bốn tầng BlocBuilder lồng nhau: chỉ [LocaleCubit] thật sự cần giá trị để truyền
      // vào MaterialApp, ba cubit còn lại (ngày đầu tuần, kiểu số tiền, định dạng ngày)
      // không đọc thẳng ở đây — nhưng vẫn phải bọc bằng BlocBuilder để đổi cài đặt là
      // build lại toàn bộ cây widget ngay, không thì `AppMoneyFormat`/`AppDateFormat`/
      // `WeekStartCubit` ở các màn đang mở vẫn đọc `.state` cũ cho tới lần build kế tiếp.
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return BlocBuilder<WeekStartCubit, WeekStartDay>(
            builder: (context, _) {
              return BlocBuilder<MoneyFormatCubit, MoneyDisplayOptions>(
                builder: (context, _) {
                  return BlocBuilder<DateFormatCubit, AppDatePattern>(
                    builder: (context, _) {
                      return MaterialApp.router(
                        title: 'Money App',
                        theme: AppTheme.theme,
                        routerConfig: AppRouter.router,
                        // Màn không có AppBar thì hệ thống tự chọn màu giờ và pin theo giao diện của
                        // máy; máy tối mà app sáng là chữ trắng nằm trên nền trắng.
                        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
                          value: (AppTheme.brightness == Brightness.dark
                                  ? SystemUiOverlayStyle.light
                                  : SystemUiOverlayStyle.dark)
                              .copyWith(statusBarColor: Colors.transparent),
                          child: AppLockGate(
                            onForgotPin: _logoutFromLock,
                            child: child!,
                          ),
                        ),
                        debugShowCheckedModeBanner: false,
                        locale: locale,
                        localizationsDelegates: AppLocalizations.localizationsDelegates,
                        supportedLocales: AppLocalizations.supportedLocales,
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
