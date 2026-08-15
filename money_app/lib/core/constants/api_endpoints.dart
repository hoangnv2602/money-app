/// API Endpoints for the Money App
/// All endpoints are relative to the base URL: /api/v1

/// ==================== AUTH ENDPOINTS ====================
class AuthEndpoints {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String verifyEmail = '/auth/verify-email';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';
}

/// ==================== DEVICE ENDPOINTS ====================
class DeviceEndpoints {
  static const String register = '/devices/register';
  static const String updateActivity = '/devices/activity';
  static const String updatePushToken = '/devices/push-token';
  static const String sessions = '/devices/sessions';
  static const String revoke = '/devices/revoke';
  static const String revokeAll = '/devices/revoke-all';

  /// Get a specific session
  static String session(String sessionId) => '/devices/sessions/$sessionId';
}

/// ==================== NOTIFICATION ENDPOINTS ====================
class NotificationEndpoints {
  static const String list = '/notifications';
  static const String unreadCount = '/notifications/unread-count';
  static const String readAll = '/notifications/read-all';
  static const String fcmRegister = '/notifications/fcm/register';

  /// Get a specific notification
  static String notification(String id) => '/notifications/$id';
  /// Mark notification as read
  static String markRead(String id) => '/notifications/$id/read';
  /// Delete notification
  static String delete(String id) => '/notifications/$id';
  /// Unregister FCM token
  static String unregisterFcm(String token) => '/notifications/fcm/$token';
}

/// ==================== TRANSACTION ENDPOINTS ====================
class TransactionEndpoints {
  static const String list = '/transactions';
  static const String create = '/transactions';
  static const String sync = '/transactions/sync';

  static String transaction(String id) => '/transactions/$id';
  static String update(String id) => '/transactions/$id';
  static String delete(String id) => '/transactions/$id';
}

/// ==================== WALLET ENDPOINTS ====================
class WalletEndpoints {
  static const String list = '/wallets';
  static const String create = '/wallets';
  static const String sync = '/wallets/sync';

  static String wallet(String id) => '/wallets/$id';
  static String update(String id) => '/wallets/$id';
  static String delete(String id) => '/wallets/$id';
}

/// ==================== CATEGORY ENDPOINTS ====================
class CategoryEndpoints {
  static const String list = '/categories';
  static const String sync = '/categories/sync';
}

/// ==================== BUDGET ENDPOINTS ====================
class BudgetEndpoints {
  static const String list = '/budgets';
  static const String create = '/budgets';
  static const String sync = '/budgets/sync';

  static String budget(String id) => '/budgets/$id';
  static String update(String id) => '/budgets/$id';
  static String delete(String id) => '/budgets/$id';
}

/// ==================== BOOK ENDPOINTS ====================
class BookEndpoints {
  static const String list = '/books';
  static const String create = '/books';
  static const String sync = '/books/sync';

  static String book(String id) => '/books/$id';
  static String update(String id) => '/books/$id';
  static String delete(String id) => '/books/$id';
}

/// ==================== SUBSCRIPTION ENDPOINTS ====================
class SubscriptionEndpoints {
  static const String list = '/subscriptions';
  static const String create = '/subscriptions';
  static const String sync = '/subscriptions/sync';

  static String subscription(String id) => '/subscriptions/$id';
  static String update(String id) => '/subscriptions/$id';
  static String delete(String id) => '/subscriptions/$id';
}

/// ==================== RECURRING ENDPOINTS ====================
class RecurringEndpoints {
  static const String list = '/recurring';
  static const String create = '/recurring';
  static const String sync = '/recurring/sync';

  static String recurring(String id) => '/recurring/$id';
  static String update(String id) => '/recurring/$id';
  static String delete(String id) => '/recurring/$id';
}

/// ==================== SYNC ENDPOINTS ====================
class SyncEndpoints {
  static const String base = '/sync';
  static const String status = '/sync/status';
  static const String batch = '/sync/batch';
  static const String conflict = '/sync/conflict';

  /// Sync a specific entity type
  static String entitySync(String entityType) => '/sync/$entityType';

  /// Get pending changes for entity type
  static String pendingChanges(String entityType) => '/sync/$entityType/pending';
}

/// ==================== REALTIME ENDPOINTS ====================
class RealtimeEndpoints {
  /// WebSocket connection URL (use wss:// instead of https://)
  static const String webSocket = '/ws';

  /// Subscribe to user-specific channel
  static String userChannel(String userId) => '/ws/user/$userId';

  /// Subscribe to device-specific channel
  static String deviceChannel(String deviceId) => '/ws/device/$deviceId';
}