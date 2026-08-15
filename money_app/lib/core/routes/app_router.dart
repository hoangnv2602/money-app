import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/main_page.dart';
import '../../features/transaction/presentation/pages/transaction_list_page.dart';
import '../../features/transaction/presentation/pages/add_transaction_page.dart';
import '../../features/wallet/presentation/pages/wallet_list_page.dart';
import '../../features/budget/presentation/pages/budget_list_page.dart';
import '../../features/subscription/presentation/pages/subscription_page.dart';
import '../../features/recurring_transaction/presentation/pages/recurring_list_page.dart';
import '../../features/book/presentation/pages/book_list_page.dart';

/// App router configuration using go_router
class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      // Splash
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),

      // Auth
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),

      // Main (Tab navigation)
      GoRoute(
        path: '/main',
        name: 'main',
        builder: (context, state) => const MainPage(),
      ),

      // Transactions
      GoRoute(
        path: '/transactions',
        name: 'transactions',
        builder: (context, state) => const TransactionListPage(),
      ),
      GoRoute(
        path: '/transactions/add',
        name: 'add-transaction',
        builder: (context, state) => const AddTransactionPage(),
      ),

      // Wallets
      GoRoute(
        path: '/wallets',
        name: 'wallets',
        builder: (context, state) => const WalletListPage(),
      ),

      // Budgets
      GoRoute(
        path: '/budgets',
        name: 'budgets',
        builder: (context, state) => const BudgetListPage(),
      ),

      // Subscriptions
      GoRoute(
        path: '/subscriptions',
        name: 'subscriptions',
        builder: (context, state) => const SubscriptionPage(),
      ),

      // Recurring
      GoRoute(
        path: '/recurring',
        name: 'recurring',
        builder: (context, state) => const RecurringListPage(),
      ),

      // Books
      GoRoute(
        path: '/books',
        name: 'books',
        builder: (context, state) => const BookListPage(),
      ),
    ],
  );
}