import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/services/realtime/connectivity_service.dart';
import '../../core/services/realtime/websocket_service.dart';
import '../../core/services/realtime/notification_service.dart';
import '../../core/services/realtime/realtime_service.dart';
import '../../core/services/realtime/device_session_service.dart';
import '../../core/services/realtime/session_manager.dart';
import '../../core/services/realtime/device_registry_service.dart';
import '../../core/services/realtime/sync/realtime_sync_service.dart';
import '../device_session/data/datasources/device_session_local_datasource.dart';
import '../device_session/data/datasources/device_session_remote_datasource.dart';
import '../device_session/data/datasources/notification_local_datasource.dart';
import '../device_session/data/repositories/device_session_repository_impl.dart';
import '../device_session/domain/repositories/device_session_repository.dart';
import '../device_session/presentation/cubit/device_session_cubit.dart';
import '../device_session/presentation/cubit/device_session_state.dart';

/// Device session module for dependency injection
class DeviceSessionModule {
  static Future<void> register(GetIt sl) async {
    // ========== LOCAL DATA SOURCES ==========
    sl.registerLazySingleton<DeviceSessionLocalDataSource>(
      () => DeviceSessionLocalDataSource(sl<AppDatabase>()),
    );

    sl.registerLazySingleton<NotificationLocalDataSource>(
      () => NotificationLocalDataSource(sl<AppDatabase>()),
    );

    // ========== REMOTE DATA SOURCES ==========
    sl.registerLazySingleton<DeviceSessionRemoteDataSource>(
      () => DeviceSessionRemoteDataSource(sl<ApiService>()),
    );

    sl.registerLazySingleton<NotificationRemoteDataSource>(
      () => NotificationRemoteDataSource(sl<ApiService>()),
    );

    // ========== REPOSITORIES ==========
    // Factory with user ID parameter
    sl.registerFactory<DeviceSessionRepository>(
      () => DeviceSessionRepositoryImpl(
        localDataSource: sl<DeviceSessionLocalDataSource>(),
        remoteDataSource: sl<DeviceSessionRemoteDataSource>(),
        userId: sl<String>(param1: 'userId'), // Injected from auth
      ),
    );

    sl.registerFactory<NotificationRepository>(
      () => NotificationRepositoryImpl(
        localDataSource: sl<NotificationLocalDataSource>(),
        remoteDataSource: sl<NotificationRemoteDataSource>(),
        userId: sl<String>(param1: 'userId'),
      ),
    );

    // ========== CUBITS ==========
    sl.registerFactory<DeviceSessionCubit>(
      () => DeviceSessionCubit(
        sessionRepository: sl<DeviceSessionRepository>(),
      ),
    );

    sl.registerFactory<NotificationCubit>(
      () => NotificationCubit(
        notificationRepository: sl<NotificationRepository>(),
      ),
    );

    // ========== SERVICES ==========
    sl.registerLazySingleton<DeviceSessionService>(
      () => DeviceSessionService(
        secureStorage: sl<FlutterSecureStorage>(),
        prefs: sl<SharedPreferences>(),
        logger: sl<Logger>(),
      ),
    );

    sl.registerLazySingleton<DeviceRegistryService>(
      () => DeviceRegistryService(
        secureStorage: sl<FlutterSecureStorage>(),
        prefs: sl<SharedPreferences>(),
        logger: sl<Logger>(),
      ),
    );

    // ========== REAL TIME SERVICES ==========
    sl.registerLazySingleton<WebSocketService>(
      () => WebSocketService(
        dio: sl<Dio>(),
        connectivityService: sl<ConnectivityService>(),
        logger: sl<Logger>(),
      ),
    );

    sl.registerLazySingleton<NotificationService>(
      () => NotificationService(
        connectivityService: sl<ConnectivityService>(),
        logger: sl<Logger>(),
      ),
    );

    sl.registerLazySingleton<RealtimeService>(
      () => RealtimeService(
        dio: sl<Dio>(),
        secureStorage: sl<FlutterSecureStorage>(),
        connectivityService: sl<ConnectivityService>(),
        webSocketService: sl<WebSocketService>(),
        notificationService: sl<NotificationService>(),
        notificationLocalDataSource: sl<NotificationLocalDataSource>(),
        logger: sl<Logger>(),
        config: const RealtimeConfig(baseUrl: 'wss://api.yourapp.com'),
      ),
    );

    sl.registerLazySingleton<SessionManager>(
      () => SessionManager(
        sessionRepository: sl<DeviceSessionRepository>(),
        notificationRepository: sl<NotificationRepository>(),
        realtimeService: sl<RealtimeService>(),
        deviceSessionService: sl<DeviceSessionService>(),
        logger: sl<Logger>(),
      ),
    );

    // ========== REAL TIME SYNC SERVICE ==========
    sl.registerLazySingleton<RealtimeSyncService>(
      () => RealtimeSyncService(
        sessionManager: sl<SessionManager>(),
        logger: sl<Logger>(),
      ),
    );
  }

  /// Initialize device session for a logged-in user
  static Future<void> initializeForUser(GetIt sl, String userId) async {
    final sessionManager = sl<SessionManager>();

    try {
      await sessionManager.initialize(userId);
    } catch (e) {
      sl<Logger>().e('DeviceSessionModule: Failed to initialize for user', e);
    }
  }

  /// Clean up on logout
  static Future<void> cleanup(GetIt sl) async {
    final sessionManager = sl<SessionManager>();
    final deviceRegistry = sl<DeviceRegistryService>();

    await sessionManager.cleanup();
    await deviceRegistry.clearRegistry();
  }
}

// Import required dependencies
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import '../../../core/network/api_service.dart';

/// Real-time sync service for handling offline sync
class RealtimeSyncService {
  final SessionManager sessionManager;
  final Logger logger;

  RealtimeSyncService({
    required this.sessionManager,
    required this.logger,
  });

  /// Handle app resume - sync any missed events
  Future<void> onAppResumed() async {
    logger.d('RealtimeSyncService: App resumed');
    await sessionManager.onAppResumed();
  }

  /// Handle app paused
  Future<void> onAppPaused() async {
    logger.d('RealtimeSyncService: App paused');
    await sessionManager.onAppPaused();
  }

  /// Force sync now
  Future<void> syncNow() async {
    logger.d('RealtimeSyncService: Force sync');
    await sessionManager.updateCurrentSessionActivity();
  }
}