import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../wallet_share/presentation/cubit/wallet_invitation_cubit.dart';
import '../../../../core/plan/plan_limits.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/home_screen_widget/home_screen_widget.dart';
import '../../../../core/push/push_notification_service.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../recurring_transaction/domain/repositories/recurring_transaction_repository.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../transaction/presentation/cubit/transaction_cubit.dart';
import '../../../transaction/presentation/pages/transaction_list_page.dart';
import '../../../transaction/presentation/pages/add_transaction_page.dart';
import '../../../transaction/presentation/pages/transfer_page.dart';
import '../../../recurring_transaction/presentation/pages/recurring_transaction_list_page.dart';
import '../../../wallet/presentation/pages/wallet_list_page.dart';
import '../../../budget/presentation/pages/budget_list_page.dart';
import '../cubit/home_cubit.dart';
import '../widgets/balance_card.dart';
import '../../../recurring_transaction/presentation/pages/bill_list_page.dart';
import '../../../assistant/domain/entities/assistant_status.dart';
import '../../../assistant/presentation/cubit/assistant_status_cubit.dart';
import '../../../assistant/presentation/receipt_scanner.dart';
import '../../../bank_inbox/presentation/cubit/bank_inbox_cubit.dart';
import '../../../bank_inbox/presentation/pages/bank_inbox_page.dart';
import '../../../bank_inbox/presentation/widgets/bank_inbox_banner.dart';
import '../widgets/bill_due_banner.dart';
import '../widgets/credit_due_banner.dart';
import '../widgets/daily_allowance_card.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/quick_actions.dart';
import '../widgets/spending_insight.dart';
import '../widgets/monthly_report.dart';
import '../widgets/insight_comparison.dart';
import '../widgets/top_spending.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/sync/services/connectivity_service.dart';
import '../../../subscription/presentation/pages/subscription_page.dart';
import '../../../quick_entry/presentation/quick_entry_sheet.dart';
import '../../../event/domain/repositories/event_repository.dart';
import '../../../event/presentation/cubit/travel_mode_cubit.dart';
import '../../../reminder/domain/repositories/reminder_repository.dart';
import '../../../reminder/presentation/pages/reminder_list_page.dart';
import '../../../wallet/presentation/pages/savings_goal_list_page.dart';
import '../../../../l10n/app_localizations.dart';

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

  /// Mở ô tìm kiếm của sổ giao dịch từ nút kính lúp ở trang chủ.
  final ValueNotifier<int> _searchTick = ValueNotifier<int>(0);

  StreamSubscription<bool>? _connectionSub;
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<int>? _monthStartSub;
  Timer? _poll;

  /// Chặn hai lượt đồng bộ chạy chồng nhau: vào app đúng lúc mạng vừa có lại thì cả hai
  /// nguồn cùng kích hoạt, và hàng đợi sẽ bị gửi trùng.
  bool _syncing = false;

  /// Máy này chưa từng tải dữ liệu của tài khoản: các bảng còn trống nên mọi thẻ sẽ hiện 0 đ
  /// và "Chưa có ví nào", người dùng tưởng mất dữ liệu. Hiện vòng quay tới khi tải xong.
  bool _firstSync = false;

  /// Ngày đang hiển thị — số dư tính tới hết hôm nay nên sang ngày mới phải tính lại, dù
  /// không có giao dịch nào đổi.
  DateTime _shownDay = DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _homeCubit = sl<HomeCubit>()..load();
    _walletCubit = sl<WalletCubit>()..loadWallets();
    _transactionCubit = sl<TransactionCubit>();

    _syncInBackground();
    _prepareOfflineUse();
    sl<WalletInvitationCubit>().start();
    sl<AssistantStatusCubit>().load();
    sl<BankInboxCubit>().load();
    _lifecycle = AppLifecycleListener(onResume: _onResume, onHide: _onHide);
    _startPolling();

    _monthStartSub = sl<MonthStartCubit>().stream.listen((_) {
      final month = MonthStart.of(DateTime.now());
      _homeCubit.load(month: month.month, year: month.year);
      setState(() {});
    });

    _remoteChangeTick.addListener(_onResume);
    _pendingRoute.addListener(_openPendingRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPendingRoute());

    // Có mạng trở lại thì đẩy ngay những gì đã ghi lúc offline. Không có bước này thì
    // hàng đợi nằm im tới lần mở app sau, và người dùng tưởng đã lưu lên server rồi.
    _connectionSub = sl<ConnectivityService>().connectionStream.listen((
      online,
    ) {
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

    final engine = sl<SyncEngine>();
    if (await engine.cursor == null && mounted) setState(() => _firstSync = true);

    final outcome = await engine.syncNow();
    _syncing = false;
    if (!mounted) return;

    final today = DateUtils.dateOnly(DateTime.now());
    final newDay = today != _shownDay;
    _shownDay = today;

    // Có dữ liệu mới về thì nạp lại những gì đang hiện; không thì để yên cho khỏi nháy.
    if (outcome.changedAnything || newDay) {
      sl<HomeScreenWidget>().refresh();
      final home = _homeCubit.load();
      await _walletCubit.loadWallets();
      if (_firstSync) await home;
    }

    if (mounted && _firstSync) setState(() => _firstSync = false);
  }

  /// Tải nhắc nhở một lượt để máy đặt lịch báo: nhắc nhở có thể vừa tạo ở máy khác, hoặc
  /// máy này vừa cài lại app. Mất mạng thì lịch đã đặt từ lần trước vẫn còn nguyên.
  Future<void> _prepareOfflineUse() async {
    await sl<PlanLimitsStore>().refresh();

    try {
      await sl<ReminderRepository>().getReminders();
    } catch (e) {
      AppLog.info('Chưa tải được nhắc nhở để đặt lịch: $e');
    }

    // Tải sẵn hai danh sách này: chưa từng mở màn đó lúc có mạng thì lúc mất mạng không
    // có gì để hiện, và không tạo được danh mục vì không biết có những nhóm nào.
    try {
      await sl<CategoryRepository>().getCategoryGroups();
      await sl<RecurringTransactionRepository>().getRecurringTransactions();
      await sl<EventRepository>().getEvents();
    } catch (e) {
      AppLog.info('Chưa tải sẵn được dữ liệu dùng lúc mất mạng: $e');
    }
  }

  ValueNotifier<String?> get _pendingRoute => PushNotificationService.instance.pendingRoute;

  ValueNotifier<int> get _remoteChangeTick => PushNotificationService.instance.remoteChangeTick;

  void _openPendingRoute() {
    final route = _pendingRoute.value;
    if (route == null || !mounted) return;

    _pendingRoute.value = null;
    context.push(route);
  }

  /// Mở lại app từ nền: người dùng chung ví có thể vừa ghi gì đó, và lời mời có thể vừa tới
  /// — nhất là khi người dùng vừa đọc email mời xong rồi quay lại đây.
  void _onResume() {
    _startPolling();
    _syncInBackground();
    sl<WalletInvitationCubit>().load();
    sl<BankInboxCubit>().load();
  }

  /// Máy khác vừa ghi thì push báo ngay, nhưng web không có push và người dùng có thể đã tắt
  /// thông báo. Chỉ hỏi khi app đang hiện để khỏi tốn pin.
  void _startPolling() {
    _poll ??= Timer.periodic(const Duration(minutes: 1), (_) => _syncInBackground());
  }

  /// Rời app là lúc màn hình chính hiện ra, và mọi thứ vừa ghi hay vừa đổi trong Cài Đặt đều đã xong.
  void _onHide() {
    _stopPolling();
    sl<HomeScreenWidget>().refresh();
  }

  void _stopPolling() {
    _poll?.cancel();
    _poll = null;
  }

  @override
  void dispose() {
    _stopPolling();
    _lifecycle.dispose();
    _remoteChangeTick.removeListener(_onResume);
    _pendingRoute.removeListener(_openPendingRoute);
    _connectionSub?.cancel();
    _monthStartSub?.cancel();
    _homeCubit.close();
    _walletCubit.close();
    _transactionCubit.close();
    _dataTick.dispose();
    _searchTick.dispose();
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
            // Mọi tab đều nhớ kỳ đang xem; đổi ngày bắt đầu tháng thì dựng lại hết từ đầu.
            key: ValueKey(MonthStart.day),
            index: _currentIndex,
            children: [
              _buildHomeTab(),
              TransactionListPage(
                cubit: _transactionCubit,
                reloadSignal: _dataTick,
                searchSignal: _searchTick,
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
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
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
              Expanded(
                child: _buildNavItem(
                  0,
                  Icons.dashboard_outlined,
                  Icons.dashboard,
                  l10n.navOverview,
                ),
              ),
              Expanded(
                child: _buildNavItem(
                  1,
                  Icons.receipt_long_outlined,
                  Icons.receipt_long,
                  l10n.navTransactions,
                ),
              ),
              const SizedBox(width: 56),
              Expanded(
                child: _buildNavItem(
                  2,
                  Icons.pie_chart_outline,
                  Icons.pie_chart,
                  l10n.navBudget,
                ),
              ),
              Expanded(
                child: BlocBuilder<WalletInvitationCubit, WalletInvitationState>(
                  bloc: sl<WalletInvitationCubit>(),
                  builder: (context, state) => _buildNavItem(
                    3,
                    Icons.account_balance_wallet_outlined,
                    Icons.account_balance_wallet,
                    l10n.account,
                    badge: state.count,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label, {
    int badge = 0,
  }) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Badge.count(
              count: badge,
              isLabelVisible: badge > 0,
              child: Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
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

  Future<void> _openQuickEntry() async {
    final result = await showQuickEntrySheet(context);
    if (!mounted) return;

    switch (result) {
      case QuickEntrySaved():
        await _reload();
      case QuickEntryEditMore(:final draft):
        await _openAddTransaction(context, template: draft);
      case null:
    }
  }

  Future<void> _scanReceipt() async {
    final scanned = await scanReceipt(context);
    if (scanned == null || !mounted) return;
    await _openAddTransaction(context, template: scanned.draft, photos: [scanned.photo]);
  }

  Future<void> _openAddTransaction(
    BuildContext context, {
    Transaction? template,
    List<Uint8List> photos = const [],
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(template: template, photos: photos),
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
          // Máy bay báo giao dịch mới đang tự vào một sự kiện.
          child: BlocBuilder<TravelModeCubit, String?>(
            bloc: sl<TravelModeCubit>(),
            builder: (context, eventId) => Icon(
              eventId == null ? Icons.add : Icons.flight,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  void _showAddTransactionSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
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
                color: AppTheme.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.addNew,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.spaceEvenly,
              children: [
                _buildAddOption(
                  Icons.receipt_long,
                  l10n.navTransactionSingular,
                  () {
                    Navigator.pop(ctx);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      isDismissible: false,
                      enableDrag: false,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const AddTransactionSheet(),
                    ).then((_) => _reload());
                  },
                ),
                _buildAddOption(Icons.swap_horiz, l10n.transfer, () {
                  Navigator.pop(ctx);
                  showFullScreenSheet(
                    context: context,
                    builder: (_) => const TransferPage(),
                  ).then((_) => _reload());
                }),
                _buildAddOption(Icons.repeat, l10n.recurringShort, () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RecurringTransactionListPage(),
                    ),
                  ).then((_) => _reload());
                }),
                BlocBuilder<AssistantStatusCubit, AssistantStatus>(
                  bloc: sl<AssistantStatusCubit>(),
                  builder: (_, status) => status.isAvailable
                      ? _buildAddOption(Icons.document_scanner_outlined, l10n.scanReceipt, () {
                          Navigator.pop(ctx);
                          _scanReceipt();
                        })
                      : const SizedBox.shrink(),
                ),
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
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
    final l10n = AppLocalizations.of(context)!;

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
                Icon(
                  Icons.cloud_off,
                  size: 48,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    l10n.couldNotLoadOverview,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: OutlinedButton(
                    onPressed: _reload,
                    child: Text(l10n.retry),
                  ),
                ),
              ],
            );
          }

          if (_firstSync) return const Center(child: CircularProgressIndicator());

          return SingleChildScrollView(
            // Luôn cuộn được để kéo-làm-mới hoạt động cả khi nội dung ngắn.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BalanceCard(
                  onSearch: () {
                    setState(() => _currentIndex = 1);
                    _searchTick.value++;
                  },
                  onReminders: () => _openPage(const ReminderListPage()),
                  betweenBalanceAndWallets: DailyAllowanceCard(
                    onTap: () => setState(() => _currentIndex = 2),
                  ),
                ),
                const SizedBox(height: 24),
                const CreditDueBanner(),
                BillDueBanner(onOpen: () => _openPage(const BillListPage())),
                BankInboxBanner(onOpen: () => _openPage(const BankInboxPage())),
                QuickActions(
                  onQuickEntry: _openQuickEntry,
                  onGoals: () => _openPage(const SavingsGoalListPage()),
                  onReminders: () => _openPage(const ReminderListPage()),
                  onSubscription: () => _openPage(const SubscriptionPage()),
                ),
                const SizedBox(height: 24),
                const SpendingInsight(),
                const SizedBox(height: 24),
                const MonthlyReport(),
                const SizedBox(height: 24),
                const InsightComparison(),
                const SizedBox(height: 24),
                const TopSpending(),
                const SizedBox(height: 24),
                RecentTransactions(
                  onViewAll: () => setState(() => _currentIndex = 1),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
