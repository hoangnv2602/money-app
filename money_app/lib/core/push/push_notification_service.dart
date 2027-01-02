import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../features/device/domain/repositories/device_repository.dart';
import '../constants/app_constants.dart';
import '../device/device_identity.dart';
import '../di/injection.dart';
import '../utils/app_log.dart';
import '../../firebase_options.dart';
import '../locale/app_text.dart';

/// Chạy ở isolate riêng khi app bị đóng/nền — không đụng tới GetIt vì DI chưa init ở đây,
/// chỉ log lại để biết push có tới hay không.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppLog.info('Push nhận khi app ở nền: ${message.messageId}');
}

/// Đăng ký nhận push (FCM), đồng bộ token với server, và điều hướng khi người dùng bấm
/// vào thông báo. Xem money_app/CLAUDE.md mục "Thiết bị đăng nhập" — token xoay vòng
/// ngoài luồng đăng nhập nên phải tự đẩy lên mỗi lần Firebase làm mới, không chỉ lúc login.
class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Máy này nhận được push thật. Khi đó server lo việc báo nhắc nhở, máy không tự đặt lịch
  /// nữa — không thì mỗi lời nhắc hiện hai lần.
  ///
  /// Phải có mã nhận push, chứ không chỉ Firebase chạy được: bản iOS ký bằng tài khoản Apple
  /// miễn phí, hay Android không có dịch vụ Google, chạy được Firebase mà không bao giờ nhận push.
  Future<bool> get canReceive async {
    await _tokenLoaded;
    return _tokenLoaded != null && sl<DeviceIdentity>().fcmToken != null;
  }

  /// Lượt lấy mã lúc mở app; null khi bản này không có Firebase.
  Future<void>? _tokenLoaded;

  /// Màn cần mở vì người dùng vừa bấm một thông báo; màn chính lấy ra mở.
  ///
  /// Không tự mở ngay từ đây: bấm thông báo lúc app đã tắt thì màn chờ còn đang kiểm
  /// phiên, chen vào lúc đó là màn được mở đứng một mình, bấm quay lại thì thoát app.
  final ValueNotifier<String?> pendingRoute = ValueNotifier(null);

  /// Tăng mỗi khi có push báo dữ liệu vừa đổi ở máy khác lúc app đang mở: màn chính kéo về
  /// ngay, không thì thông báo nói một đằng còn danh sách bên dưới vẫn như cũ.
  final ValueNotifier<int> remoteChangeTick = ValueNotifier(0);

  /// Tăng mỗi khi có thông báo tới lúc app đang mở, để số trên cái chuông đổi theo ngay.
  final ValueNotifier<int> receivedTick = ValueNotifier(0);

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Web push cần thêm VAPID key + service worker riêng — ngoài phạm vi lần này.
    // `flutter run -d chrome` (luồng dev chính của app) vẫn chạy bình thường, chỉ không
    // có push.
    if (kIsWeb) {
      AppLog.info('Bỏ qua push notification trên web.');
      return;
    }

    // Trước cả Firebase: nhắc nhở đặt lịch trên máy vẫn chạy khi chưa cấu hình push.
    try {
      await _initLocalNotifications();
    } catch (e, stackTrace) {
      AppLog.error('Không khởi tạo được thông báo trên máy', e, stackTrace);
    }

    // Kiểm trước khi khởi tạo: khoá rỗng làm SDK iOS ném lỗi ở tầng native, try/catch của
    // Dart không bắt được và app thoát ngay lúc mở.
    if (_isPlaceholderConfig) {
      AppLog.info(
        'Bản build này không có cấu hình Firebase nên không có push. Xem docs/phat-hanh.md.',
      );
      return;
    }

    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (e, stackTrace) {
      AppLog.error('Không khởi tạo được Firebase — bỏ qua push notification', e, stackTrace);
      return;
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _requestPermission();

    // Tự hiện thông báo bằng flutter_local_notifications thay vì để iOS tự hiện —
    // tránh hiện hai lần khi app đang mở.
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );

    // Không chờ: `main` đợi hàm này rồi mới vẽ app, mà lấy token phải gọi mạng.
    _tokenLoaded = _loadToken().timeout(const Duration(seconds: 15), onTimeout: () {});

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      sl<DeviceIdentity>().fcmToken = newToken;
      unawaited(_pushTokenIfLoggedIn(newToken));
    });

    FirebaseMessaging.onMessage.listen(_showLocalNotification);
    FirebaseMessaging.onMessageOpenedApp.listen((message) => _navigateFromData(message.data));

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) _navigateFromData(initialMessage.data);
  }

  /// Lấy token hỏng là chuyện thường: máy mất mạng, Android không có dịch vụ Google, hay bản iOS ký bằng tài khoản
  /// Apple miễn phí (không có quyền push). Lúc đó app vẫn phải mở được, chỉ không có push.
  Future<void> _loadToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      sl<DeviceIdentity>().fcmToken = token;
      await _pushTokenIfLoggedIn(token);
    } catch (e) {
      AppLog.info('Chưa lấy được mã nhận push: $e');
    }
  }

  bool get _isPlaceholderConfig => DefaultFirebaseOptions.currentPlatform.apiKey.isEmpty;

  Future<void> _requestPermission() async {
    await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true);

    // Android 13+ (API 33) cần quyền runtime riêng để HIỆN thông báo — token FCM vẫn lấy
    // được dù thiếu quyền này, nhưng người dùng sẽ không thấy gì.
    if (defaultTargetPlatform == TargetPlatform.android) {
      await Permission.notification.request();
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('ic_notification');
    // Không xin quyền ngay lúc mở app: người mới chưa biết để làm gì thì dễ bấm từ chối,
    // mà iOS chỉ cho hỏi đúng một lần.
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: (response) => _navigateFromPayload(response.payload),
    );

    final launch = await _localNotifications.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _open(_routeFromPayload(launch!.notificationResponse?.payload));
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    if (const {'shared_wallet', 'wallet_invitation', 'own_activity', 'bank_transaction'}
        .contains(message.data['type'])) {
      remoteChangeTick.value++;
    }

    final notification = message.notification;
    if (notification == null) return;
    receivedTick.value++;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'default_channel',
        appText.notificationChannel,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
      payload: jsonEncode(message.data),
    );
  }

  void _navigateFromPayload(String? payload) => _open(_routeFromPayload(payload));

  void _navigateFromData(Map<String, dynamic> data) => _open(routeOf(data));

  void _open(String? route) {
    if (route != null) pendingRoute.value = route;
  }

  String? _routeFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;

    try {
      return routeOf(jsonDecode(payload) as Map<String, dynamic>);
    } catch (e) {
      AppLog.error('Không đọc được payload thông báo', e);
      return null;
    }
  }

  static String? routeOf(Map<String, dynamic> data) => switch (data['type']) {
        'reminder' => '/reminders',
        'recurring_rule' => '/recurring',
        'bill' => '/bills',
        'budget' => '/budgets',
        'credit_due' => '/wallets/${data['relatedId']}',
        'wallet_invitation' => '/wallet-invitations',
        'own_activity' => '/transactions',
        'shared_wallet' => Uri(
            path: '/transactions',
            queryParameters: {'walletId': data['relatedId'].toString()},
          ).toString(),
        _ => null,
      };

  Future<void> _pushTokenIfLoggedIn(String token) async {
    final session = await sl<FlutterSecureStorage>().read(key: StorageKeys.authToken);
    if (session == null || session.isEmpty) return;

    try {
      await sl<DeviceRepository>().updateFcmToken(token);
    } catch (e, stackTrace) {
      AppLog.error('Không cập nhật được FCM token lên server', e, stackTrace);
    }
  }
}
