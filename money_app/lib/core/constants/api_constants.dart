/// API configuration
class ApiConstants {
  ApiConstants._();

  // Base URL - change for production
  static const String baseUrl = 'https://api.supperapp.com';

  // API version
  static const String apiVersion = '/api/v1';

  // Endpoints
  static const String auth = '$apiVersion/auth';
  static const String login = '$auth/login';
  static const String register = '$auth/register';
  static const String logout = '$auth/logout';
  static const String currentUser = '$auth/me';

  static const String books = '$apiVersion/books';
  static const String transactions = '$apiVersion/transactions';
  static const String wallets = '$apiVersion/wallets';
  static const String categories = '$apiVersion/categories';
  static const String budgets = '$apiVersion/budgets';
  static const String subscriptions = '$apiVersion/subscriptions';
  static const String recurringTransactions = '$apiVersion/recurring-transactions';
}