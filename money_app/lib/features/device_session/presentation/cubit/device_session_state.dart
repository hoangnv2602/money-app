import 'package:equatable/equatable.dart';

import '../../domain/entities/device_session.dart';

/// State for DeviceSessionCubit
class DeviceSessionState extends Equatable {
  final List<DeviceSession> sessions;
  final DeviceSession? currentSession;
  final bool isLoading;
  final String? error;
  final bool isSyncing;

  const DeviceSessionState({
    this.sessions = const [],
    this.currentSession,
    this.isLoading = false,
    this.error,
    this.isSyncing = false,
  });

  /// Get other sessions (excluding current)
  List<DeviceSession> get otherSessions {
    if (currentSession == null) return sessions;
    return sessions.where((s) => s.id != currentSession!.id).toList();
  }

  /// Get count of other active sessions
  int get otherSessionsCount => otherSessions.length;

  /// Check if there are other active sessions
  bool get hasOtherSessions => otherSessionsCount > 0;

  DeviceSessionState copyWith({
    List<DeviceSession>? sessions,
    DeviceSession? currentSession,
    bool? isLoading,
    String? error,
    bool? isSyncing,
  }) {
    return DeviceSessionState(
      sessions: sessions ?? this.sessions,
      currentSession: currentSession ?? this.currentSession,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  List<Object?> get props => [sessions, currentSession, isLoading, error, isSyncing];
}

/// State for NotificationCubit
class NotificationState extends Equatable {
  final List<AppNotification> notifications;
  final int unreadCount;
  final bool isLoading;
  final String? error;

  const NotificationState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = false,
    this.error,
  });

  bool get hasUnread => unreadCount > 0;
  bool get hasNotifications => notifications.isNotEmpty;

  NotificationState copyWith({
    List<AppNotification>? notifications,
    int? unreadCount,
    bool? isLoading,
    String? error,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [notifications, unreadCount, isLoading, error];
}

/// Import notification entity
import '../../domain/entities/notification.dart';