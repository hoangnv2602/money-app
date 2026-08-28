import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/features/device/domain/entities/customer_device.dart';
import 'package:money_app/features/device/domain/entities/device_list.dart';
import 'package:money_app/features/device/presentation/widgets/device_limit_sheet.dart';

/// Lỗi 403 DEVICE_LIMIT_REACHED mang theo danh sách thiết bị. Bóc sai lớp vỏ này thì màn
/// đăng nhập chỉ hiện được một dòng chữ và người dùng không có cách nào tự thoát ra.
void main() {
  DioException limitError() => DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 403,
          data: {
            'success': false,
            'error': {
              'code': 'DEVICE_LIMIT_REACHED',
              'message': 'Gói của bạn cho phép 2 thiết bị. Hãy đăng xuất một thiết bị rồi thử lại.',
              'maxDevices': 2,
              'devices': [
                {
                  'id': 'aaaaaaaa-0000-0000-0000-000000000001',
                  'deviceId': 'dev-A',
                  'deviceName': 'iPhone 15',
                  'platform': 'ios',
                  'hasFcmToken': false,
                  'createdAt': '2026-08-20T10:00:00Z',
                  'lastSeenAt': '2026-08-21T10:00:00Z',
                  'daysSinceLastSeen': 1,
                  'isCurrentDevice': false,
                },
                {
                  'id': 'aaaaaaaa-0000-0000-0000-000000000002',
                  'deviceId': 'dev-B',
                  'deviceName': 'Android 13',
                  'platform': 'android',
                  'hasFcmToken': true,
                  'createdAt': '2026-08-19T10:00:00Z',
                  'lastSeenAt': '2026-08-22T10:00:00Z',
                  'daysSinceLastSeen': 0,
                  'isCurrentDevice': false,
                },
              ],
            },
          },
        ),
      );

  test('lỗi 403 hết hạn mức được bóc thành DeviceLimitException kèm thiết bị', () {
    final failure = AppException.from(limitError());

    expect(failure, isA<DeviceLimitException>());
    final limit = failure as DeviceLimitException;
    expect(limit.maxDevices, 2);
    expect(limit.devices.map((d) => d.deviceId), ['dev-A', 'dev-B']);
    expect(limit.message, contains('2 thiết bị'));
  });

  test('lỗi 403 thường vẫn là AppException, không phải DeviceLimitException', () {
    final failure = AppException.from(DioException(
      requestOptions: RequestOptions(path: '/wallets'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/wallets'),
        statusCode: 403,
        data: {
          'success': false,
          'error': {'code': 'FORBIDDEN', 'message': 'Không có quyền.'},
        },
      ),
    ));

    expect(failure, isNot(isA<DeviceLimitException>()));
    expect(failure.message, 'Không có quyền.');
  });

  test('mất mạng thì thông điệp là tiếng Việt, không phải chuỗi debug của Dio', () {
    final failure = AppException.from(DioException(
      requestOptions: RequestOptions(path: '/auth/login'),
      type: DioExceptionType.connectionError,
    ));

    expect(failure.message, contains('Không kết nối được'));
  });

  test('DeviceList biết mình đã đầy hạn mức', () {
    final devices = [
      CustomerDevice(
        id: '1',
        deviceId: 'dev-A',
        createdAt: DateTime(2026, 8, 20),
        lastSeenAt: DateTime(2026, 8, 21),
      ),
    ];

    expect(DeviceList(devices: devices, maxDevices: 1).isFull, isTrue);
    expect(DeviceList(devices: devices, maxDevices: 2).isFull, isFalse);
  });

  testWidgets('hộp thoại chọn thiết bị trả về id thiết bị được chạm', (tester) async {
    final limit = AppException.from(limitError()) as DeviceLimitException;
    String? picked;

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () async {
              picked = await showDeviceLimitSheet(
                context,
                message: limit.message,
                maxDevices: limit.maxDevices,
                devices: limit.devices,
              );
            },
            child: const Text('mở'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    expect(find.text('Đã đủ 2 thiết bị'), findsOneWidget);
    expect(find.text('iPhone 15'), findsOneWidget);
    expect(find.text('Android 13'), findsOneWidget);

    await tester.tap(find.text('iPhone 15'));
    await tester.pumpAndSettle();

    expect(picked, 'aaaaaaaa-0000-0000-0000-000000000001');
  });

  testWidgets('đóng hộp thoại mà không chọn thì không đăng xuất thiết bị nào', (tester) async {
    final limit = AppException.from(limitError()) as DeviceLimitException;
    String? picked = 'chua-goi';

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () async {
              picked = await showDeviceLimitSheet(
                context,
                message: limit.message,
                maxDevices: limit.maxDevices,
                devices: limit.devices,
              );
            },
            child: const Text('mở'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();

    expect(picked, isNull);
  });
}
