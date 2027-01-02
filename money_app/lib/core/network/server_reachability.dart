import 'dart:async';

import 'package:dio/dio.dart';

/// Nhớ rằng đang không tới được server, để các lần gọi sau báo mất mạng ngay thay vì mỗi lần lại chờ
/// hết thời gian kết nối: mở màn nào cũng quay vài giây dù dữ liệu đã nằm sẵn trong máy.
///
/// Khi đang mất, lần gọi kế tiếp thăm dò server một nhịp ngắn; thấy server trả lời thì cho đi tiếp luôn.
class ServerReachability extends Interceptor {
  /// Server có mặt thì trả lời trong khoảng này; lâu hơn thì coi như vẫn mất.
  static const _grace = Duration(milliseconds: 700);

  /// Vừa thăm dò hỏng thì thôi, màn nào gọi liền vài API cũng không phải chờ thêm.
  static const _retryAfter = Duration(seconds: 5);

  final Future<bool> Function() _probe;
  final DateTime Function() _clock;
  final _restored = StreamController<void>.broadcast();

  bool _isDown = false;
  DateTime? _lastProbe;
  Future<bool>? _probing;

  ServerReachability(this._probe, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  bool get isDown => _isDown;

  /// Bắn khi server trả lời trở lại sau một lúc mất.
  Stream<void> get onRestored => _restored.stream;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (!_isDown || _isUserWaiting(options.path) || await _isBack()) {
      handler.next(options);
      return;
    }
    handler.reject(DioException.connectionError(
      requestOptions: options,
      reason: 'server unreachable',
    ));
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _markUp();
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout || DioExceptionType.connectionError:
        _isDown = true;
      case DioExceptionType.badResponse:
        _markUp();
      default:
        // Gửi hay nhận chậm chưa chắc là mất server: có thể chỉ là một việc nặng.
        break;
    }
    handler.next(err);
  }

  /// Đăng nhập, đăng ký: người dùng vừa bấm và không có gì trong máy để dùng tạm.
  bool _isUserWaiting(String path) =>
      path.contains('/auth/login') ||
      path.contains('/auth/register') ||
      path.contains('/auth/google') ||
      path.contains('/auth/forgot-password');

  Future<bool> _isBack() async {
    final last = _lastProbe;
    if (_probing == null && last != null && _clock().difference(last) < _retryAfter) return false;

    final probing = _probing ??= _runProbe();
    return probing.timeout(_grace, onTimeout: () => false);
  }

  Future<bool> _runProbe() async {
    var isUp = false;
    try {
      isUp = await _probe();
    } catch (_) {
      // Không tới được thì vẫn là đang mất.
    }
    _lastProbe = _clock();
    _probing = null;
    if (isUp) _markUp();
    return isUp;
  }

  void _markUp() {
    if (!_isDown) return;
    _isDown = false;
    _restored.add(null);
  }
}
