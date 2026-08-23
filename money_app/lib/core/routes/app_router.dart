import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/main_page.dart';
import '../../features/transaction/presentation/pages/transaction_list_page.dart';
import '../../features/transaction/presentation/pages/add_transaction_page.dart';
import '../../features/transaction/presentation/pages/transfer_page.dart';
import '../../features/device/presentation/pages/device_list_page.dart';
import '../../features/wallet/presentation/pages/savings_goal_list_page.dart';
import '../../features/reminder/presentation/pages/reminder_list_page.dart';
import '../../features/wallet/domain/entities/wallet.dart';
import '../../features/wallet/presentation/pages/wallet_form_page.dart';
import '../../features/wallet/presentation/pages/wallet_list_page.dart';
import '../../features/budget/presentation/pages/budget_form_page.dart';
import '../../features/budget/presentation/pages/budget_list_page.dart';
import '../../features/subscription/presentation/pages/subscription_page.dart';
import '../../features/recurring_transaction/presentation/pages/recurring_transaction_list_page.dart';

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
        builder: (context, state) => const TransactionListPage(),
      ),
      GoRoute(
        path: '/transactions/add',
        name: 'add-transaction',
        builder: (context, state) => const AddTransactionPage(),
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

      // Màn chọn loại ví đẩy sang đây kèm WalletType qua `extra`. Route này từng
      // thiếu, nên chọn loại ví xong là go_router báo lỗi không tìm thấy đường đi.
      GoRoute(
        path: '/wallet-form',
        name: 'wallet-form',
        builder: (context, state) =>
            WalletFormPage(walletType: state.extra as WalletType),
      ),

      // Budgets
      // Form ngân sách nhận BudgetFormArgs qua `extra`: có Budget = sửa, không có =
      // tạo mới cho tháng đang xem. Route này từng thiếu nên nút "Thêm ngân sách"
      // không mở được gì.
      GoRoute(
        path: '/budget-form',
        name: 'budget-form',
        builder: (context, state) => BudgetFormPage(
          args: state.extra as BudgetFormArgs? ?? const BudgetFormArgs(),
        ),
      ),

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
        builder: (context, state) => const RecurringTransactionListPage(),
      ),

    ],
  );
}