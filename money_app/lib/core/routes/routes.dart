/// Route names constants
class Routes {
  Routes._();

  // Auth
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';

  // Main
  static const String main = '/main';

  // Transactions
  static const String transactions = '/transactions';
  static const String transactionDetail = '/transactions/:id';

  // Wallets
  static const String wallets = '/wallets';
  static const String walletDetail = '/wallets/:id';

  // Budgets
  static const String budgets = '/budgets';

  // Subscriptions
  static const String subscriptions = '/subscriptions';

  // Recurring
  static const String recurring = '/recurring';

  // Books
  static const String books = '/books';

  // Categories
  static const String categories = '/categories';

  // Settings
  static const String settings = '/settings';
}