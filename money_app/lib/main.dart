import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';
import 'core/di/injection.dart';
import 'core/push/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize date formatting for Vietnamese locale
  await initializeDateFormatting('vi');

  // Initialize dependency injection
  await initializeDependencies();

  // Đăng ký nhận push trước khi vào app: đăng nhập/đăng ký cần có FcmToken sẵn trong
  // DeviceIdentity ngay lượt gửi đầu tiên.
  await PushNotificationService.instance.initialize();

  runApp(const MoneyApp());
}