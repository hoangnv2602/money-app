import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_lock/presentation/cubit/app_lock_cubit.dart';
import '../../../app_lock/presentation/pages/app_lock_page.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/pages/change_password_page.dart';
import '../../../auth/presentation/pages/profile_form_page.dart';
import '../../../auth/presentation/pages/verify_email_page.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../../subscription/presentation/cubit/subscription_cubit.dart';
import '../../../transaction/presentation/pages/export_page.dart';
import '../../../transaction_import/presentation/transaction_import_page.dart';
import '../../domain/entities/wallet.dart';
import '../../../../core/finance/finance_calculator.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/app_percent.dart';
import '../../../recurring_transaction/presentation/pages/bill_list_page.dart';
import '../../../recurring_transaction/presentation/pages/recurring_transaction_list_page.dart';
import '../cubit/wallet_cubit.dart';
import '../../../device/presentation/pages/device_list_page.dart';
import 'savings_goal_list_page.dart';
import '../../../reminder/presentation/pages/reminder_list_page.dart';
import 'wallet_overview_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../assistant/domain/entities/assistant_status.dart';
import '../../../assistant/presentation/cubit/assistant_status_cubit.dart';
import '../../../assistant/presentation/pages/assistant_page.dart';
import '../../../../core/locale/device_locale.dart';
import '../../../../core/locale/system_names.dart';
import '../../../bank_inbox/presentation/cubit/bank_inbox_cubit.dart';
import '../../../bank_inbox/presentation/pages/bank_inbox_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../settings/presentation/pages/support_page.dart';
import '../../../settings/presentation/pages/about_page.dart';
import '../../../category/presentation/pages/category_list_page.dart';
import '../../../debt/presentation/pages/debt_book_page.dart';
import '../../../event/presentation/cubit/travel_mode_cubit.dart';
import '../../../event/presentation/pages/event_list_page.dart';
import '../../../wallet_share/presentation/cubit/wallet_invitation_cubit.dart';
import '../../../wallet_share/presentation/pages/wallet_invitation_list_page.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/money_text.dart';

class WalletListPage extends StatelessWidget {
  const WalletListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<WalletCubit>()..loadWallets()),
        // Tổng số dư (đã tính theo loại tiền, trừ ví bị loại khỏi tổng) để đưa sang màn
        // "Ví Của Tôi" khi bấm vào — dùng chung một chỗ tính với BalanceCard ở trang
        // chủ, không tự cộng lại ở đây.
        //
        // Không để lazy: chỉ có một chỗ đọc nó, và đọc đúng lúc bấm, nên để lazy thì lần bấm
        // đầu tiên nó mới bắt đầu tải và tổng số dư hiện 0 đ.
        BlocProvider(lazy: false, create: (_) => sl<HomeCubit>()..load()),
        // Hạng tài khoản lấy từ gói thuê bao đang hoạt động, không gắn cứng "Premium".
        BlocProvider(
          create: (_) => sl<SubscriptionCubit>()..loadSubscription(),
        ),
        // AuthCubit chưa được cung cấp ở trên MainPage: thiếu nó thì nút đăng xuất và
        // hồ sơ người dùng sẽ ném ProviderNotFoundException ngay khi chạm vào.
        BlocProvider(create: (_) => sl<AuthCubit>()..checkAuthStatus()),
      ],
      child: const _WalletListPageContent(),
    );
  }
}

class _WalletListPageContent extends StatelessWidget {
  const _WalletListPageContent();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      // Đăng xuất hoặc đổi mật khẩu xong thì phiên hết hiệu lực, phải rời khỏi app ngay.
      listener: (context, state) {
        if (state is AuthUnauthenticated) context.go('/login');
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          l10n.account,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: Icon(
                Icons.refresh,
                color: AppTheme.textSecondary,
                size: 20,
              ),
              tooltip: l10n.reload,
              onPressed: () {
                // Bấm tải lại là muốn số mới nhất từ server, không phải số trong máy.
                context.read<WalletCubit>().loadWallets(forceRefresh: true);
                context.read<SubscriptionCubit>().loadSubscription();
                sl<WalletInvitationCubit>().load();
              },
            ),
          ),
        ],
      ),
      body: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildProfileCard(context),
                const SizedBox(height: 16),
                ?_buildGoalCard(context, state),
                BlocBuilder<AssistantStatusCubit, AssistantStatus>(
                  bloc: sl<AssistantStatusCubit>(),
                  builder: (context, assistant) => _buildMenuGroup(l10n.accountGroupMoney, [
                  if (assistant.isAvailable)
                    _buildMenuItem(
                      icon: Icons.auto_awesome_outlined,
                      iconColor: Colors.purple,
                      label: l10n.assistant,
                      onTap: () => _push(context, const AssistantPage()),
                    ),
                  _buildMenuItem(
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: AppTheme.primaryColor,
                    label: l10n.myWallets,
                    detail: state is WalletLoaded
                        ? l10n.walletCount(state.wallets.length)
                        : null,
                    onTap: () => _openWalletOverview(context),
                  ),
                  BlocBuilder<WalletInvitationCubit, WalletInvitationState>(
                    bloc: sl<WalletInvitationCubit>(),
                    builder: (context, invitations) => _buildMenuItem(
                      icon: Icons.group_add_outlined,
                      iconColor: AppTheme.primaryColor,
                      label: l10n.walletInvitations,
                      detail: invitations.count == 0
                          ? null
                          : l10n.invitationCount(invitations.count),
                      onTap: () => _openInvitations(context),
                    ),
                  ),
                  // Có mục tiêu rồi thì thẻ phía trên đã là lối vào.
                  if (_featuredGoal(state) == null)
                    _buildMenuItem(
                      icon: Icons.flag_outlined,
                      iconColor: Colors.deepPurple,
                      label: l10n.savingsGoals,
                      onTap: () => _openGoals(context),
                    ),
                  if (_usesVietnameseBanks(state))
                  BlocBuilder<BankInboxCubit, BankInboxState>(
                    bloc: sl<BankInboxCubit>(),
                    builder: (context, inbox) => _buildMenuItem(
                      icon: Icons.account_balance_outlined,
                      iconColor: Colors.blue,
                      label: l10n.bankInbox,
                      detail: inbox.items.isEmpty ? null : '${inbox.items.length}',
                      onTap: () => _push(context, const BankInboxPage()),
                    ),
                  ),
                  _buildMenuItem(
                    icon: Icons.handshake_outlined,
                    iconColor: Colors.brown,
                    label: l10n.debtBook,
                    onTap: () => _push(context, const DebtBookPage()),
                  ),
                  BlocBuilder<TravelModeCubit, String?>(
                    bloc: sl<TravelModeCubit>(),
                    builder: (context, travelEventId) => _buildMenuItem(
                      icon: Icons.luggage_outlined,
                      iconColor: Colors.indigo,
                      label: l10n.events,
                      detail: travelEventId == null ? null : l10n.travelMode,
                      onTap: () => _push(context, const EventListPage()),
                    ),
                  ),
                  _buildMenuItem(
                    icon: Icons.category_outlined,
                    iconColor: Colors.pink,
                    label: l10n.category,
                    onTap: () => _push(context, const CategoryListPage()),
                  ),
                  _buildMenuItem(
                    icon: Icons.repeat,
                    iconColor: Colors.teal,
                    label: l10n.recurringTransactionTitle,
                    onTap: () =>
                        _push(context, const RecurringTransactionListPage()),
                  ),
                  _buildMenuItem(
                    icon: Icons.receipt_long_outlined,
                    iconColor: Colors.deepOrange,
                    label: l10n.bills,
                    onTap: () => _push(context, const BillListPage()),
                  ),
                  _buildMenuItem(
                    icon: Icons.notifications_outlined,
                    iconColor: Colors.orange,
                    label: l10n.reminders,
                    onTap: () => _push(context, const ReminderListPage()),
                  ),
                  _buildMenuItem(
                    icon: Icons.file_download_outlined,
                    iconColor: Colors.green,
                    label: l10n.exportFile,
                    onTap: () => _push(context, const ExportPage()),
                  ),
                  _buildMenuItem(
                    icon: Icons.file_upload_outlined,
                    iconColor: Colors.teal,
                    label: l10n.importFile,
                    onTap: () => _push(context, const TransactionImportPage()),
                  ),
                  ]),
                ),
                _buildMenuGroup(l10n.accountGroupSecurity, [
                  if (context.select<AuthCubit, bool>((c) => switch (c.state) {
                        AuthAuthenticated(:final user?) => !user.emailVerified,
                        _ => false,
                      }))
                    _buildMenuItem(
                      icon: Icons.mark_email_unread_outlined,
                      iconColor: Colors.orange,
                      label: l10n.verifyEmail,
                      detail: l10n.emailNotVerified,
                      onTap: () => _verifyEmail(context),
                    ),
                  _buildMenuItem(
                    icon: Icons.person_outline,
                    iconColor: AppTheme.primaryColor,
                    label: l10n.manageAccount,
                    onTap: () => _showProfile(context),
                  ),
                  _buildMenuItem(
                    icon: Icons.lock_outline,
                    iconColor: Colors.blue,
                    label: l10n.changePassword,
                    onTap: () => _openChangePassword(context),
                  ),
                  BlocBuilder<AppLockCubit, AppLockState>(
                    bloc: sl<AppLockCubit>(),
                    builder: (context, state) => _buildMenuItem(
                      icon: Icons.phonelink_lock,
                      iconColor: Colors.green,
                      label: l10n.appLock,
                      detail: state.enabled ? l10n.appLockOn : l10n.appLockOff,
                      onTap: () => _push(context, const AppLockPage()),
                    ),
                  ),
                  _buildMenuItem(
                    icon: Icons.devices_outlined,
                    iconColor: Colors.deepPurple,
                    label: l10n.loggedInDevices,
                    onTap: () => _push(context, const DeviceListPage()),
                  ),
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    iconColor: Colors.teal,
                    label: l10n.settingsTitle,
                    onTap: () => _push(context, const SettingsPage()),
                  ),
                ]),

                _buildMenuGroup(l10n.accountGroupInfo, [
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    iconColor: Colors.blue,
                    label: l10n.support,
                    onTap: () => _push(context, const SupportPage()),
                  ),
                  _buildMenuItem(
                    icon: Icons.info_outline,
                    iconColor: Colors.blueGrey,
                    label: l10n.aboutUs,
                    onTap: () => _push(context, const AboutPage()),
                  ),
                ]),

                // Logout button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmLogout(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.cardColor,
                      foregroundColor: Colors.red,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppTheme.errorColor.withValues(alpha: 0.2)),
                      ),
                    ),
                    icon: const Icon(Icons.logout, size: 20),
                    label: Text(
                      l10n.logout,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // App version
                Text(
                  l10n.appVersion(AppConstants.appVersion),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Hồ sơ thật lấy từ /auth/me qua AuthCubit, hạng tài khoản lấy từ gói đang hoạt động.
  Widget _buildProfileCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final user = authState is AuthAuthenticated ? authState.user : null;
        final name = (user?.name.isNotEmpty ?? false)
            ? user!.name
            : l10n.defaultUserName;
        final email = user?.email ?? '';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _initials(name),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildPlanBadge(context),
            ],
          ),
        );
      },
    );
  }

  /// Huy hiệu hạng tài khoản. Trước đây luôn hiện "TÀI KHOẢN PREMIUM" bất kể thực tế.
  Widget _buildPlanBadge(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, state) {
        final subscription = state is SubscriptionLoaded
            ? state.subscription
            : null;
        final isPro = subscription?.isActive ?? false;

        final color = isPro ? AppTheme.warningColor : AppTheme.textSecondary;
        final badge = Material(
          color: isPro ? AppTheme.warningColor.withValues(alpha: 0.15) : AppTheme.cardColor,
          shape: StadiumBorder(
            side: BorderSide(color: isPro ? color : AppTheme.borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/subscriptions'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPro ? Icons.star : Icons.star_border,
                    color: color,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 90),
                    child: Text(
                      isPro ? systemName(subscription!.planName) : l10n.freePlanShort,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        return Tooltip(
          message: isPro
              ? l10n.planActiveUntil(
                  systemName(subscription!.planName),
                  AppDateFormat.date(subscription.endDate.toLocal()),
                )
              : l10n.freeAccountUpgrade,
          child: badge,
        );
      },
    );
  }

  Future<void> _push(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Future<void> _verifyEmail(BuildContext context) async {
    if (!await VerifyEmailPage.open(context)) return;
    sl<WalletInvitationCubit>().load();
    if (context.mounted) await context.read<AuthCubit>().refreshUser();
  }

  Future<void> _openInvitations(BuildContext context) async {
    await _push(context, const WalletInvitationListPage());
    // Trong màn đó có thể vừa xác minh email xong.
    if (context.mounted) await context.read<AuthCubit>().refreshUser();
  }

  Future<void> _openGoals(BuildContext context) async {
    await _push(context, const SavingsGoalListPage());
    if (context.mounted) context.read<WalletCubit>().loadWallets();
  }

  /// Cả hai nguồn khoản ngân hàng (SePay, thông báo trên máy) chỉ đọc được ngân hàng Việt Nam.
  bool _usesVietnameseBanks(WalletState state) =>
      DeviceLocale.country == 'VN' ||
      (state is WalletLoaded && state.allWallets.any((w) => w.currency == 'VND'));

  /// Mục tiêu đáng chú ý nhất: chưa đạt và có hạn gần nhất. Đạt hết rồi thì lấy cái đầu.
  Wallet? _featuredGoal(WalletState state) {
    if (state is! WalletLoaded) return null;
    final goals = state.wallets.where((w) => w.isGoal).toList();
    final open = goals.where((w) => w.balance < w.targetAmount!).toList()
      ..sort((a, b) {
        final x = a.targetDate, y = b.targetDate;
        if (x == null || y == null) {
          return (x == null ? 1 : 0) - (y == null ? 1 : 0);
        }
        return x.compareTo(y);
      });
    return open.firstOrNull ?? goals.firstOrNull;
  }

  Widget? _buildGoalCard(BuildContext context, WalletState state) {
    final goal = _featuredGoal(state);
    if (goal == null) return null;

    final l10n = AppLocalizations.of(context)!;
    final progress = (goal.balance / goal.targetAmount!).clamp(0.0, 1.0);
    final daysLeft = FinanceCalculator.goalDaysLeft(
      targetDate: goal.targetDate,
      now: DateTime.now(),
    );
    final isDone = goal.balance >= goal.targetAmount!;
    final isOverdue = !isDone && daysLeft != null && daysLeft < 0;
    final note = isDone
        ? l10n.goalReached
        : daysLeft == null
        ? null
        : daysLeft < 0
        ? l10n.goalOverdueBy(-daysLeft)
        : l10n.daysLeftOnly(daysLeft);
    final small = TextStyle(fontSize: 11, color: AppTheme.textSecondary);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openGoals(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.savingsGoals,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      l10n.viewAll,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildIconTile(
                      Icons.savings_outlined,
                      AppTheme.warningColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  goal.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                progressPercentText(progress * 100),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: AppTheme.borderColor,
                              valueColor: AlwaysStoppedAnimation(
                                isDone
                                    ? Colors.green
                                    : isOverdue
                                        ? Colors.red
                                        : AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: MoneyText(
                                  '${AppMoneyFormat.decimal(goal.balance)} / '
                                  '${AppMoneyFormat.currency(goal.targetAmount!, goal.currency)}',
                                  style: small,
                                ),
                              ),
                              if (note != null) ...[
                                const SizedBox(width: 8),
                                Text(note, style: small),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuGroup(String title, List<Widget> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Material(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, item) in items.indexed) ...[
                  if (index > 0) _buildDivider(),
                  item,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openWalletOverview(BuildContext context) async {
    final homeCubit = context.read<HomeCubit>();

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WalletOverviewPage(homeCubit: homeCubit)),
    );
    if (context.mounted) context.read<WalletCubit>().loadWallets();
  }

  /// Chữ cái đầu của tên, dùng làm ảnh đại diện khi chưa có avatar.
  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.characters.take(1).toString().toUpperCase();
    }

    return (parts[parts.length - 2].characters.take(1).toString() +
            parts.last.characters.take(1).toString())
        .toUpperCase();
  }

  Future<void> _showProfile(BuildContext context) async {
    // showFullScreenSheet dựng route mới ngoài cây widget của WalletListPage.build —
    // phải mang theo instance AuthCubit hiện có bằng .value, không thì ProfileFormPage
    // đọc AuthCubit sẽ ném ProviderNotFoundException.
    final authCubit = context.read<AuthCubit>();
    await showFullScreenSheet(
      context: context,
      builder: (_) => BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: const ProfileFormPage(),
      ),
    );
  }

  Future<void> _openChangePassword(BuildContext context) async {
    // Cùng lý do với _showProfile: phải mang theo instance AuthCubit hiện có bằng
    // .value.
    final authCubit = context.read<AuthCubit>();
    await showFullScreenSheet(
      context: context,
      builder: (_) => BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: const ChangePasswordPage(),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final authCubit = context.read<AuthCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.logout),
        content: Text(l10n.logoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.logout, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await authCubit.logout();
  }

  Widget _buildIconTile(IconData icon, Color color) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Icon(icon, color: AppTheme.onSurface(color), size: 18),
  );

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    String? detail,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            _buildIconTile(icon, iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            if (detail != null) ...[
              Text(
                detail,
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.textSecondary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 64, color: AppTheme.subtleColor);
  }
}
