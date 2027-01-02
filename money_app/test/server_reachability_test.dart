import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/constants/app_constants.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/network/api_service.dart';
import 'package:money_app/core/network/server_reachability.dart';

class _Server implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions options) answer;
  int calls = 0;

  _Server(this.answer);

  @override
  Future<ResponseBody> fetch(
      RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async {
    calls++;
    return answer(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object body) => ResponseBody.fromString(jsonEncode(body), status,
    headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});

Never _unreachable(RequestOptions options) =>
    throw DioException.connectionTimeout(timeout: Duration.zero, requestOptions: options);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mất server', () {
    late bool up;
    late int probes;
    late DateTime now;
    late _Server server;
    late ServerReachability reachability;
    late Dio dio;

    setUp(() {
      up = false;
      probes = 0;
      now = DateTime(2027);
      server = _Server((o) => up ? _json(200, {'ok': true}) : _unreachable(o));
      reachability = ServerReachability(() async {
        probes++;
        return up;
      }, clock: () => now);
      dio = Dio()
        ..httpClientAdapter = server
        ..interceptors.add(reachability);
    });

    Future<void> fails(String path) => expectLater(
        dio.get<void>('http://x$path'),
        throwsA(predicate((e) => AppException.from(e!).isOffline)));

    test('lần sau báo mất mạng ngay, không gọi lại và không thăm dò dồn dập', () async {
      await fails('/a');
      await fails('/b');
      await fails('/c');

      expect((server.calls, probes), (1, 1));
    });

    test('server có lại thì lần gọi kế tiếp đi luôn và báo cho app', () async {
      var restored = 0;
      reachability.onRestored.listen((_) => restored++);
      await fails('/a');
      await fails('/a');

      up = true;
      now = now.add(const Duration(seconds: 6));
      final response = await dio.get<Map<String, dynamic>>('http://x/a');

      expect(response.data, {'ok': true});
      expect((reachability.isDown, restored), (false, 1));
    });

    test('đăng nhập thì luôn gọi thật', () async {
      await fails('/a');
      await fails('/auth/login');

      expect(server.calls, 2);
    });

    test('server trả lỗi vẫn là có server', () async {
      server = _Server((o) => _json(500, {}));
      dio.httpClientAdapter = server;
      await expectLater(dio.get<void>('http://x/a'), throwsA(isA<DioException>()));

      expect(reachability.isDown, isFalse);
    });
  });

  group('đổi token', () {
    const storage = FlutterSecureStorage();

    Future<AppException> callWith(int? refreshStatus) async {
      FlutterSecureStorage.setMockInitialValues(
          {StorageKeys.authToken: 'cũ', StorageKeys.refreshToken: 'vé'});
      final adapter = _Server((o) {
        if (!o.path.contains('/auth/refresh')) return _json(401, {});
        return refreshStatus == null ? _unreachable(o) : _json(refreshStatus, {});
      });
      final api = ApiService(
        dio: Dio()..httpClientAdapter = adapter,
        refreshDio: Dio()..httpClientAdapter = adapter,
      );
      try {
        await api.get('/wallets');
      } on AppException catch (e) {
        return e;
      }
      throw StateError('phải hỏng');
    }

    test('rớt mạng lúc đổi token thì giữ phiên và báo là mất mạng', () async {
      expect((await callWith(null)).isOffline, isTrue);
      expect(await storage.read(key: StorageKeys.authToken), 'cũ');
    });

    test('server đang hỏng cũng không xoá phiên', () async {
      await callWith(503);
      expect(await storage.read(key: StorageKeys.refreshToken), 'vé');
    });

    test('server từ chối thật thì mới xoá phiên', () async {
      expect((await callWith(401)).isOffline, isFalse);
      expect(await storage.read(key: StorageKeys.authToken), isNull);
    });
  });
}
