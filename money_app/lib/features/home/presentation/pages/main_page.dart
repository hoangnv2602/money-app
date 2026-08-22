import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../transaction/presentation/cubit/transaction_cubit.dart';
import '../../../transaction/presentation/pages/transaction_list_page.dart';
import '../../../transaction/presentation/pages/add_transaction_page.dart';
import '../../../transaction/presentation/pages/transfer_page.dart';
import '../../../recurring_transaction/presentation/pages/recurring_transaction_list_page.dart';
import '../../../wallet/presentation/pages/wallet_list_page.dart';
import '../../../wallet/presentation/pages/add_wallet_page.dart';
import '../../../budget/presentation/pages/budget_list_page.dart';
import '../cubit/home_cubit.dart';
import '../widgets/balance_card.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/quick_actions.dart';
import '../widgets/money_insider.dart';
import '../widgets/monthly_report.dart';
import '../widgets/top_spending.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/sync/services/connectivity_service.dart';
import '../../../subscription/presentation/pages/subscription_page.dart';
import '../../../reminder/presentation/pages/reminder_list_page.dart';
import '../../../goal/presentation/pages/goal_list_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  /// Giữ ở State để mọi tab và mọi luồng thêm/sửa đều nạp lại đúng một cubit.
  late final HomeCubit _homeCubit;
  late final WalletCubit _walletCubit;

  /// Giữ ở đây để [_reload] chạm tới được — xem [TransactionListPage.cubit].
  late final TransactionCubit _transactionCubit;

  /// Đánh nhịp cho sổ giao dịch nạp lại — xem [TransactionListPage.reloadSignal].
  final ValueNotifier<int> _dataTick = ValueNotifier<int>(0);

  StreamSubscription<bool>? _connectionSub;

  /// Chặn hai lượt đồng bộ chạy chồng nhau: vào app đúng lúc mạng vừa có lại thì cả hai
  /// nguồn cùng kích hoạt, và hàng đợi sẽ bị gửi trùng.
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _homeCubit = sl<HomeCubit>()..load();
    _walletCubit = sl<WalletCubit>()..loadWallets();
    _transactionCubit = sl<TransactionCubit>();

    _syncInBackground();

    // Có mạng trở lại thì đẩy ngay những gì đã ghi lúc offline. Không có bước này thì
    // hàng đợi nằm im tới lần mở app sau, và người dùng tưởng đã lưu lên server rồi.
    _connectionSub = sl<ConnectivityService>().connectionStream.listen((online) {
      if (online) _syncInBackground();
    });
  }

  /// Đồng bộ một lượt khi vào app: đẩy những gì đã ghi lúc không có mạng, rồi kéo về
  /// thay đổi từ máy khác.
  ///
  /// Chạy ở nền và nuốt lỗi: mất mạng là chuyện bình thường, các màn hình đã có dữ liệu
  /// trong máy để hiển thị nên không có gì để báo cho người dùng.
  Future<void> _syncInBackground() async {
    if (_syncing) return;
    _syncing = true;

    final outcome = await sl<SyncEngine>().syncNow();
    _syncing = false;

    // Có dữ liệu mới về thì nạp lại những gì đang hiện; không thì để yên cho khỏi nháy.
    if (!mounted || !outcome.changedAnything) return;

    _homeCubit.load();
    _walletCubit.loadWallets();
  }

  @override
  void dispose() {
    _connectionSub?.cancel();
    _homeCubit.close();
    _walletCubit.close();
    _transactionCubit.close();
    _dataTick.dispose();
    super.dispose();
  }

  /// Gọi sau mỗi thao tác làm đổi số liệu (thêm ví, thêm giao dịch).
  /// Sổ giao dịch cũng phải nạp lại: nó nằm trong `IndexedStack` nên không dựng lại
  /// khi màn thêm mới đóng, và cache của cubit vẫn giữ danh sách trước thao tác.
  Future<void> _reload() async {
    _dataTick.value++;

    await Future.wait([_homeCubit.refresh(), _walletCubit.loadWallets()]);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _homeCubit),
        BlocProvider.value(value: _walletCubit),
        BlocProvider.value(value: _transactionCubit),
      ],
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _currentIndex,
            children: [
              _buildHomeTab(),
              TransactionListPage(
                cubit: _transactionCubit,
                reloadSignal: _dataTick,
              ),
              const BudgetListPage(),
              const WalletListPage(),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
        floatingActionButton: _buildFAB(),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildNavItem(0, Icons.dashboard_outlined, Icons.dashboard, 'Tổng quan')),
              Expanded(child: _buildNavItem(1, Icons.receipt_long_outlined, Icons.receipt_long, 'Sổ giao dịch')),
              const SizedBox(width: 56),
              Expanded(child: _buildNavItem(2, Icons.pie_chart_outline, Icons.pie_chart, 'Ngân sách')),
              Expanded(child: _buildNavItem(3, Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, 'Tài khoản')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? AppTheme.primaryColor : Colors.grey,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? AppTheme.primaryColor : Colors.grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Mở một màn hình rồi nạp lại trang chủ khi quay về: người dùng có thể vừa thêm
  /// mục tiêu hay giao dịch định kỳ, số liệu ở đây phải đổi theo.
  Future<void> _openPage(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) await _reload();
  }

  Future<void> _openAddTransaction(BuildContext context) async {

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTransactionSheet(),
    );

    if (mounted) await _reload();
  }

  Widget _buildFAB() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.primaryColor,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showAddTransactionSheet(context),
          borderRadius: BorderRadius.circular(25),
          child: const Icon(
            Icons.add,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }

  void _showAddTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Thêm mới',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAddOption(Icons.account_balance_wallet, 'Ví', () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddWalletPage()),
                  ).then((_) => _reload());
                }),
                _buildAddOption(Icons.receipt_long, 'Giao dịch', () {
                  Navigator.pop(ctx);
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    isDismissible: false,
                    enableDrag: false,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const AddTransactionSheet(),
                  ).then((_) => _reload());
                }),
                _buildAddOption(Icons.swap_horiz, 'Chuyển tiền', () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TransferPage()),
                  ).then((_) => _reload());
                }),
                _buildAddOption(Icons.repeat, 'Định kỳ', () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RecurringTransactionListPage()),
                  ).then((_) => _reload());
                }),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAddOption(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    return RefreshIndicator(
      onRefresh: _reload,
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          // Lỗi mạng/hết phiên: báo rõ và cho thử lại, thay vì hiện màn hình toàn số 0
          // trông như người dùng không có dữ liệu.
          if (state is HomeError) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 80),
                const Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'Không tải được dữ liệu tổng quan',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: OutlinedButton(
                    onPressed: _reload,
                    child: const Text('Thử lại'),
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            // Luôn cuộn được để kéo-làm-mới hoạt động cả khi nội dung ngắn.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BalanceCard(),
                const SizedBox(height: 24),
                QuickActions(
                  onAddTransaction: () => _openAddTransaction(context),
                  onGoals: () => _openPage(const GoalListPage()),
                  onReminders: () => _openPage(const ReminderListPage()),
                  onSubscription: () => _openPage(const SubscriptionPage()),
                ),
                const SizedBox(height: 24),
                const MoneyInsider(),
                const SizedBox(height: 24),
                const MonthlyReport(),
                const SizedBox(height: 24),
                const TopSpending(),
                const SizedBox(height: 24),
                const RecentTransactions(),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}