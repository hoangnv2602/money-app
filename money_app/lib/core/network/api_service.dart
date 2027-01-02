import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

/// API Service for making HTTP requests
class ApiService {
  final Dio _dio;

  /// Không gắn interceptor: đổi token mà đi qua [_dio] thì vòng lặp tự gọi lại chính nó.
  final Dio _refreshDio;
  final FlutterSecureStorage _secureStorage;

  ApiService({
    required Dio dio,
    Dio? refreshDio,
    FlutterSecureStorage? secureStorage,
    Future<String> Function()? deviceId,
    Future<String?> Function()? timeZone,
    String Function()? language,
  })  : _dio = dio,
        _refreshDio = refreshDio ?? Dio(dio.options),
        _secureStorage = secureStorage ?? const FlutterSecureStorage() {
    _dio.interceptors.add(InterceptorsWrapper(
      // Server cần biết máy nào vừa ghi để chỉ báo cho các máy còn lại.
      onRequest: (options, handler) async {
        if (deviceId != null) options.headers['X-Device-Id'] = await deviceId();
        // Server cắt ngày theo múi giờ này. Hỏi lại mỗi lần vì người dùng có thể vừa bay sang nước khác.
        final zone = await timeZone?.call();
        if (zone != null) options.headers['X-Time-Zone'] = zone;
        // Câu báo lỗi, thông báo và email của server theo ngôn ngữ đang chọn trong app, không theo máy.
        if (language != null) options.headers['Accept-Language'] = language();
        handler.next(options);
      },
      onResponse: _unwrapEnvelope,
      onError: _refreshOnUnauthorized,
    ));
  }

  /// Chặn nhiều request cùng lúc kích hoạt nhiều lần refresh song song.
  Future<String?>? _refreshInFlight;

  /// Base URL of the API. Override at build time:
  /// `flutter run --dart-define=API_BASE_URL=https://api.example.com/api`
  String get baseUrl => const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://localhost:5177/api',
      );

  /// The API answers with { success, data, error, meta } on every route.
  /// Callers only care about the payload, so unwrap it here and keep `meta`
  /// available on `response.extra` for paged endpoints.
  void _unwrapEnvelope(Response response, ResponseInterceptorHandler handler) {
    final body = response.data;
    if (body is Map<String, dynamic> &&
        body.containsKey('success') &&
        body.containsKey('data')) {
      response.extra = {...response.extra, 'meta': body['meta']};
      response.data = body['data'];
    }
    handler.next(response);
  }

  /// Set auth token
  Future<void> setAuthToken(String token) async {
    await _secureStorage.write(key: StorageKeys.authToken, value: token);
  }

  /// Get auth token
  Future<String?> getAuthToken() async {
    return _secureStorage.read(key: StorageKeys.authToken);
  }

  /// Clear auth token
  Future<void> clearAuthToken() async {
    await _secureStorage.delete(key: StorageKeys.authToken);
    await _secureStorage.delete(key: StorageKeys.refreshToken);
  }

  /// Access token sống 60 phút. Khi hết hạn, API trả 401 cho mọi endpoint — thay vì đá
  /// người dùng ra màn hình đăng nhập, đổi refresh token lấy token mới rồi chạy lại đúng
  /// request vừa hỏng.
  Future<void> _refreshOnUnauthorized(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final isUnauthorized = error.response?.statusCode == 401;
    final path = error.requestOptions.path;

    // Không refresh cho chính các endpoint auth, và mỗi request chỉ thử lại một lần.
    final isAuthCall = path.contains('/auth/login') ||
        path.contains('/auth/register') ||
        path.contains('/auth/refresh');
    final alreadyRetried = error.requestOptions.extra['__retried__'] == true;

    if (!isUnauthorized || isAuthCall || alreadyRetried) {
      handler.next(error);
      return;
    }

    final String? newToken;
    try {
      newToken = await (_refreshInFlight ??=
          _refreshAccessToken().whenComplete(() => _refreshInFlight = null));
    } on DioException catch (refreshError) {
      // Rớt mạng đúng lúc đổi token: phiên vẫn còn tốt, xoá đi là đá người dùng ra màn đăng nhập.
      handler.next(refreshError);
      return;
    }

    if (newToken == null) {
      // Refresh token cũng hỏng: xoá phiên để app đưa người dùng về đăng nhập.
      await clearAuthToken();
      handler.next(error);
      return;
    }

    final options = error.requestOptions
      ..headers['Authorization'] = 'Bearer $newToken'
      ..extra['__retried__'] = true;

    try {
      handler.resolve(await _dio.fetch(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Đổi refresh token lấy cặp token mới. Null khi server từ chối; không hỏi được server thì ném lỗi.
  Future<String?> _refreshAccessToken() async {
    final refreshToken = await _secureStorage.read(key: StorageKeys.refreshToken);
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final response = await _refreshDio.post(
        '$baseUrl/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final body = response.data;
      final data = body is Map<String, dynamic> && body.containsKey('data')
          ? body['data'] as Map<String, dynamic>?
          : body as Map<String, dynamic>?;

      final newAccessToken = data?['accessToken'] as String?;
      final newRefreshToken = data?['refreshToken'] as String?;

      if (newAccessToken == null || newAccessToken.isEmpty) return null;

      await _secureStorage.write(key: StorageKeys.authToken, value: newAccessToken);

      // API xoay vòng refresh token: vé cũ bị thu hồi ngay khi dùng.
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        await _secureStorage.write(key: StorageKeys.refreshToken, value: newRefreshToken);
      }

      return newAccessToken;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != null && status >= 400 && status < 500 && status != 429) return null;
      rethrow;
    }
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _send((opts) => _dio.get(
            '$baseUrl$path',
            queryParameters: queryParameters,
            options: opts,
          ), options);

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _send((opts) => _dio.post(
            '$baseUrl$path',
            data: data,
            queryParameters: queryParameters,
            options: opts,
          ), options);

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _send((opts) => _dio.put(
            '$baseUrl$path',
            data: data,
            queryParameters: queryParameters,
            options: opts,
          ), options);

  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _send((opts) => _dio.patch(
            '$baseUrl$path',
            data: data,
            queryParameters: queryParameters,
            options: opts,
          ), options);

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _send((opts) => _dio.delete(
            '$baseUrl$path',
            data: data,
            queryParameters: queryParameters,
            options: opts,
          ), options);

  /// Điểm duy nhất mọi request đi qua: gắn token rồi quy DioException về
  /// [AppException]. Gom vào đây để không tầng nào phía trên phải biết tới Dio —
  /// và để thông điệp lỗi tiếng Việt của API không bị mất trên đường lên UI.
  Future<Response> _send(
    Future<Response> Function(Options options) request,
    Options? options,
  ) async {
    try {
      return await request(await _applyAuth(options));
    } on DioException catch (error) {
      throw AppException.from(error);
    }
  }

  /// Apply auth token to options
  Future<Options> _applyAuth(Options? options) async {
    final token = await getAuthToken();
    final opts = options ?? Options();

    // Chuỗi rỗng cũng phải bỏ qua: gửi 'Bearer ' rỗng thì API trả 401 y như không
    // đăng nhập, mà lại khó lần ra vì app tưởng mình đang có token.
    if (token != null && token.isNotEmpty) {
      opts.headers = {
        ...?opts.headers,
        'Authorization': 'Bearer $token',
      };
    }

    return opts;
  }
}