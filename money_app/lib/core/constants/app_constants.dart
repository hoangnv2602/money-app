/// App-wide constants
class AppConstants {
  AppConstants._();

  static const String appName = 'Money App';
  static const String appVersion = '1.0.0';

  // Default book ID (for development)
}

/// Route names
class RouteNames {
  RouteNames._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String transactionList = '/transactions';
  static const String addTransaction = '/transactions/add';
  static const String editTransaction = '/transactions/edit';
  static const String walletList = '/wallets';
  static const String addWallet = '/wallets/add';
  static const String walletDetail = '/wallets/:id';
  static const String budgetList = '/budgets';
  static const String addBudget = '/budgets/add';
  static const String subscriptionList = '/subscriptions';
  static const String recurringList = '/recurring';
  static const String categoryList = '/categories';
}

/// Storage keys
class StorageKeys {
  StorageKeys._();

  static const String authToken = 'auth_token';

  /// Vé làm mới phiên; API trả kèm ở cả /auth/login lẫn /auth/register.
  static const String refreshToken = 'refresh_token';
  static const String user = 'user';

  /// Mã ngôn ngữ người dùng tự chọn ('vi'/'en'); vắng mặt = theo hệ điều hành.
  static const String languageCode = 'language_code';
}