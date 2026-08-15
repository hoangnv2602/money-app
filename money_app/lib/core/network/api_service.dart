import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

/// API Service for making HTTP requests
class ApiService {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  ApiService({
    required Dio dio,
    FlutterSecureStorage? secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  /// Get base URL from config
  String get baseUrl => 'https://api.yourapp.com/api/v1';

  /// Set auth token
  Future<void> setAuthToken(String token) async {
    await _secureStorage.write(key: 'auth_token', value: token);
  }

  /// Get auth token
  Future<String?> getAuthToken() async {
    return _secureStorage.read(key: 'auth_token');
  }

  /// Clear auth token
  Future<void> clearAuthToken() async {
    await _secureStorage.delete(key: 'auth_token');
  }

  /// GET request
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final opts = await _applyAuth(options);
    return _dio.get(
      '$baseUrl$path',
      queryParameters: queryParameters,
      options: opts,
    );
  }

  /// POST request
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final opts = await _applyAuth(options);
    return _dio.post(
      '$baseUrl$path',
      data: data,
      queryParameters: queryParameters,
      options: opts,
    );
  }

  /// PUT request
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final opts = await _applyAuth(options);
    return _dio.put(
      '$baseUrl$path',
      data: data,
      queryParameters: queryParameters,
      options: opts,
    );
  }

  /// PATCH request
  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final opts = await _applyAuth(options);
    return _dio.patch(
      '$baseUrl$path',
      data: data,
      queryParameters: queryParameters,
      options: opts,
    );
  }

  /// DELETE request
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final opts = await _applyAuth(options);
    return _dio.delete(
      '$baseUrl$path',
      data: data,
      queryParameters: queryParameters,
      options: opts,
    );
  }

  /// Apply auth token to options
  Future<Options> _applyAuth(Options? options) async {
    final token = await getAuthToken();
    final opts = options ?? Options();

    if (token != null) {
      opts.headers = {
        ...?opts.headers,
        'Authorization': 'Bearer $token',
      };
    }

    return opts;
  }
}