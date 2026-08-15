import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/device_session.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/device_session_repository.dart';
import 'device_session_state.dart';

/// Cubit for managing device sessions
/// IMPORTANT: Reads from local SQLite only, never calls API directly
class DeviceSessionCubit extends Cubit<DeviceSessionState> {
  final DeviceSessionRepository _sessionRepository;
  StreamSubscription<List<DeviceSession>>? _sessionsSubscription;

  DeviceSessionCubit({
    required DeviceSessionRepository sessionRepository,
  })  : _sessionRepository = sessionRepository,
        super(const DeviceSessionState());

  /// Load all active sessions from local database
  Future<void> loadSessions() async {
    emit(state.copyWith(isLoading: true));

    try {
      // Read from local database (offline-first)
      final sessions = await _sessionRepository.getActiveSessions();

      // Get current session
      final currentSession = await _sessionRepository.getCurrentSession();

      emit(state.copyWith(
        sessions: sessions,
        currentSession: currentSession,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Không thể tải danh sách phiên: $e',
      ));
    }
  }

  /// Start watching sessions for real-time updates
  void watchSessions() {
    _sessionsSubscription?.cancel();

    // Watch from repository (which watches local database)
    _sessionsSubscription = _sessionRepository.watchNotifications().listen((_) {
      // Re-fetch when database changes
      loadSessions();
    });
  }

  /// Revoke a specific session
  Future<void> revokeSession(String sessionId) async {
    try {
      await _sessionRepository.revokeSession(sessionId);
      // Local database will update, UI will react via stream
    } catch (e) {
      emit(state.copyWith(
        error: 'Không thể thu hồi phiên: $e',
      ));
    }
  }

  /// Revoke all other sessions
  Future<void> revokeAllOtherSessions() async {
    try {
      await _sessionRepository.revokeAllOtherSessions();
      // Local database will update
    } catch (e) {
      emit(state.copyWith(
        error: 'Không thể thu hồi tất cả phiên khác: $e',
      ));
    }
  }

  /// Delete a session
  Future<void> deleteSession(String sessionId) async {
    try {
      await _sessionRepository.deleteSession(sessionId);
    } catch (e) {
      emit(state.copyWith(
        error: 'Không thể xóa phiên: $e',
      ));
    }
  }

  /// Sync sessions from server
  Future<void> syncSessions() async {
    emit(state.copyWith(isSyncing: true));

    try {
      await _sessionRepository.syncSessions();
      await loadSessions();
    } catch (e) {
      emit(state.copyWith(
        isSyncing: false,
        error: 'Không thể đồng bộ phiên: $e',
      ));
    }
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }

  @override
  Future<void> close() {
    _sessionsSubscription?.cancel();
    return super.close();
  }
}

/// Cubit for managing notifications
/// IMPORTANT: Reads from local SQLite only, never calls API directly
class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository _notificationRepository;
  StreamSubscription<List<AppNotification>>? _notificationsSubscription;

  NotificationCubit({
    required NotificationRepository notificationRepository,
  })  : _notificationRepository = notificationRepository,
        super(const NotificationState());

  /// Load notifications from local database
  Future<void> loadNotifications({int? limit}) async {
    emit(state.copyWith(isLoading: true));

    try {
      // Read from local database only
      final notifications = await _notificationRepository.getNotifications(limit: limit);
      final unreadCount = await _notificationRepository.getUnreadCount();

      emit(state.copyWith(
        notifications: notifications,
        unreadCount: unreadCount,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Không thể tải thông báo: $e',
      ));
    }
  }

  /// Start watching notifications for real-time updates
  void watchNotifications() {
    _notificationsSubscription?.cancel();

    _notificationsSubscription = _notificationRepository.watchNotifications().listen((notifications) async {
      final unreadCount = await _notificationRepository.getUnreadCount();

      emit(state.copyWith(
        notifications: notifications,
        unreadCount: unreadCount,
      ));
    });
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationRepository.markAsRead(notificationId);
      // Local database will update
    } catch (e) {
      emit(state.copyWith(
        error: 'Không thể đánh dấu đã đọc: $e',
      ));
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _notificationRepository.markAllAsRead();
    } catch (e) {
      emit(state.copyWith(
        error: 'Không thể đánh dấu tất cả đã đọc: $e',
      ));
    }
  }

  /// Dismiss notification
  Future<void> dismissNotification(String notificationId) async {
    try {
      await _notificationRepository.dismissNotification(notificationId);
    } catch (e) {
      emit(state.copyWith(
        error: 'Không thể bỏ thông báo: $e',
      ));
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationRepository.deleteNotification(notificationId);
    } catch (e) {
      emit(state.copyWith(
        error: 'Không thể xóa thông báo: $e',
      ));
    }
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      await _notificationRepository.clearAllNotifications();
    } catch (e) {
      emit(state.copyWith(
        error: 'Không thể xóa tất cả thông báo: $e',
      ));
    }
  }

  /// Sync notifications from server
  Future<void> syncNotifications() async {
    emit(state.copyWith(isLoading: true));

    try {
      await _notificationRepository.syncNotifications();
      await loadNotifications();
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Không thể đồng bộ thông báo: $e',
      ));
    }
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }

  @override
  Future<void> close() {
    _notificationsSubscription?.cancel();
    return super.close();
  }
}