import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/app_log.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/main_page.dart';
import '../../features/transaction/presentation/pages/transaction_list_page.dart';
import '../../features/transaction/presentation/pages/add_transaction_page.dart';
import '../../features/transaction/presentation/pages/transfer_page.dart';
import '../../features/device/presentation/pages/device_list_page.dart';
import '../../features/wallet_share/presentation/pages/wallet_invitation_list_page.dart';
import '../../features/wallet/presentation/pages/savings_goal_list_page.dart';
import '../../features/reminder/presentation/pages/reminder_list_page.dart';
import '../../features/wallet/presentation/pages/wallet_detail_page.dart';
import '../../features/wallet/presentation/pages/wallet_list_page.dart';
import '../../features/budget/presentation/pages/budget_list_page.dart';
import '../../features/subscription/presentation/pages/subscription_page.dart';
import '../../features/recurring_transaction/presentation/pages/bill_list_page.dart';
import '../../features/recurring_transaction/presentation/pages/recurring_transaction_list_page.dart';

/// App router configuration using go_router
class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Cho chỗ không có sẵn `BuildContext`.
  static BuildContext? get rootContext => _rootNavigatorKey.currentContext;

  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    // Liên kết cũ hay sai thì về màn đầu, thay cho trang "Page Not Found" chữ tiếng Anh của go_router.
    onException: (context, state, router) {
      AppLog.error('Không có màn nào ở ${state.uri}');
      router.go('/');
    },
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

      // Mục tiêu tiết kiệm
      GoRoute(
        path: '/goals',
        name: 'goals',
        builder: (context, state) => const SavingsGoalListPage(),
      ),

      // Nhắc nhở
      GoRoute(
        path: '/reminders',
        name: 'reminders',
        builder: (context, state) => const ReminderListPage(),
      ),

      // Chuyển tiền giữa hai ví
      GoRoute(
        path: '/transfer',
        name: 'transfer',
        builder: (context, state) => const TransferPage(),
      ),

      // Transactions
      GoRoute(
        path: '/transactions',
        name: 'transactions',
        builder: (context, state) => TransactionListPage(
          initialWalletId: state.uri.queryParameters['walletId'],
        ),
      ),
      GoRoute(
        path: '/transactions/add',
        name: 'add-transaction',
        builder: (context, state) => const Scaffold(body: AddTransactionPage()),
      ),

      // Thiết bị đã đăng nhập
      GoRoute(
        path: '/devices',
        name: 'devices',
        builder: (context, state) => const DeviceListPage(),
      ),

      // Wallets
      GoRoute(
        path: '/wallets',
        name: 'wallets',
        builder: (context, state) => const WalletListPage(),
      ),
      GoRoute(
        path: '/wallets/:id',
        builder: (context, state) => WalletDetailPage(walletId: state.pathParameters['id']!),
      ),

      // Budgets
      // Form ngân sách nay mở bằng showFullScreenSheet trực tiếp từ BudgetListPage
      // (giống mọi form tạo/sửa khác), không qua go_router — không cần deep-link.
      GoRoute(
        path: '/budgets',
        name: 'budgets',
        builder: (context, state) => const BudgetListPage(),
      ),

      // Lời mời dùng chung ví
      GoRoute(
        path: '/wallet-invitations',
        name: 'wallet-invitations',
        builder: (context, state) => const WalletInvitationListPage(),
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
        builder: (context, state) => const RecurringTransactionListPage(),
      ),
      GoRoute(
        path: '/bills',
        name: 'bills',
        builder: (context, state) => const BillListPage(),
      ),

    ],
  );
}