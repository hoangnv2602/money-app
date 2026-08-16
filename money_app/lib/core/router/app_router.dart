import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/main_page.dart';
import '../../features/budget/presentation/pages/budget_list_page.dart';
import '../../features/budget/presentation/pages/budget_form_page.dart';
import '../../features/transaction/presentation/pages/add_transaction_page.dart';
import '../../features/wallet/presentation/pages/wallet_form_page.dart';
import '../../features/recurring_transaction/presentation/pages/recurring_list_page.dart';
import '../../features/recurring_transaction/presentation/pages/recurring_form_page.dart';
import '../../features/recurring_transaction/domain/entities/recurring_transaction.dart';
import '../../features/wallet/domain/entities/wallet.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const MainPage(),
      routes: [
        GoRoute(
          path: 'budget-list',
          builder: (context, state) => const BudgetListPage(),
        ),
        GoRoute(
          path: 'budget-form',
          builder: (context, state) => BudgetFormPage(),
        ),
        GoRoute(
          path: 'add-transaction',
          builder: (context, state) => const AddTransactionPage(),
        ),
        GoRoute(
          path: 'wallet-form',
          builder: (context, state) => WalletFormPage(
            walletType: state.extra as WalletType? ?? WalletType.cash,
          ),
        ),
        GoRoute(
          path: 'recurring-list',
          builder: (context, state) => const RecurringListPage(),
        ),
        GoRoute(
          path: 'recurring-form',
          builder: (context, state) => RecurringFormPage(
            recurringTransaction: state.extra as RecurringTransaction?,
          ),
        ),
      ],
    ),
  ],
);
