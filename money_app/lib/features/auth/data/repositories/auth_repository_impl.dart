import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/di/injection.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Auth repository implementation with offline-first approach
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  @override
  Future<String> login(String email, String password) async {
    final data = await remoteDataSource.login(email, password);
    final token = data['accessToken'] as String? ?? data['token'] as String? ?? '';
    await secureStorage.write(key: 'auth_token', value: token);
    return token;
  }

  @override
  Future<String> register(String email, String password, String name) async {
    final data = await remoteDataSource.register(email, password, name);
    final token = data['accessToken'] as String? ?? data['token'] as String? ?? '';
    await secureStorage.write(key: 'auth_token', value: token);
    return token;
  }

  @override
  Future<void> logout() async {
    try {
      await remoteDataSource.logout();
    } catch (_) {}
    await secureStorage.delete(key: 'auth_token');
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await secureStorage.read(key: 'auth_token');
    return token != null && token.isNotEmpty;
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      return await remoteDataSource.getCurrentUser();
    } catch (_) {
      return null;
    }
  }
}