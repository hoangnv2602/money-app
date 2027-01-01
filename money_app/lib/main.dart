import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'app.dart';
import 'core/di/injection.dart';
import 'core/home_screen_widget/home_screen_widget.dart';
import 'core/push/push_notification_service.dart';
import 'features/app_lock/presentation/cubit/app_lock_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Tên thứ và tháng của mọi thứ tiếng. Số tiền luôn viết bằng chữ số 0-9 nên ngày cũng vậy.
  await initializeDateFormatting();
  DateFormat.useNativeDigitsByDefaultFor('ar', false);

  // Initialize dependency injection
  await initializeDependencies();

  // Đăng ký nhận push trước khi vào app: đăng nhập/đăng ký cần có FcmToken sẵn trong
  // DeviceIdentity ngay lượt gửi đầu tiên.
  await PushNotificationService.instance.initialize();

  await sl<AppLockCubit>().load();

  await HomeScreenWidget.listenForTaps(
      (route) => PushNotificationService.instance.pendingRoute.value = route);

  runApp(const MoneyApp());
}