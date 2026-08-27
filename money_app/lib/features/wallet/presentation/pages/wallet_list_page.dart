import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../../subscription/presentation/cubit/subscription_cubit.dart';
import '../cubit/wallet_cubit.dart';
import '../../../device/presentation/pages/device_list_page.dart';
import 'savings_goal_list_page.dart';
import '../../../reminder/presentation/pages/reminder_list_page.dart';
import 'wallet_overview_page.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/file_export.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../../transaction/domain/services/transaction_csv_exporter.dart';
import '../../../category/domain/repositories/category_repository.dart';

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
        BlocProvider(create: (_) => sl<HomeCubit>()..load()),
        // Hạng tài khoản lấy từ gói thuê bao đang hoạt động, không gắn cứng "Premium".
        BlocProvider(create: (_) => sl<SubscriptionCubit>()..loadSubscription()),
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
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Tài khoản',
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
              icon: const Icon(Icons.refresh, color: AppTheme.textSecondary, size: 20),
              tooltip: 'Tải lại',
              onPressed: () {
                // Bấm tải lại là muốn số mới nhất từ server, không phải số trong máy.
                context.read<WalletCubit>().loadWallets(forceRefresh: true);
                context.read<SubscriptionCubit>().loadSubscription();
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
                _buildWalletsMenuItem(context, state),
                const SizedBox(height: 16),

                // Menu items
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildMenuItem(
                        icon: Icons.person_outline,
                        iconColor: AppTheme.primaryColor,
                        label: 'Quản lý tài khoản',
                        onTap: () => _showProfile(context),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.flag_outlined,
                        iconColor: Colors.deepPurple,
                        label: 'Mục tiêu tiết kiệm',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SavingsGoalListPage()),
                        ),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.file_download_outlined,
                        iconColor: Colors.green,
                        label: 'Xuất file CSV',
                        onTap: () => _exportCsv(context),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.notifications_outlined,
                        iconColor: Colors.orange,
                        label: 'Nhắc nhở',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ReminderListPage()),
                        ),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.devices_outlined,
                        iconColor: Colors.deepPurple,
                        label: 'Thiết bị đã đăng nhập',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DeviceListPage()),
                        ),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.lock_outline,
                        iconColor: Colors.blue,
                        label: 'Đổi mật khẩu',
                        onTap: () => _showChangePassword(context),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.language,
                        iconColor: Colors.teal,
                        label: 'Ngôn ngữ',
                        trailing: const Text(
                          'Tiếng Việt',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        onTap: () => _showNotImplemented(context, 'Đổi ngôn ngữ'),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.dark_mode_outlined,
                        iconColor: Colors.indigo,
                        label: 'Giao diện',
                        trailing: const Text(
                          'Sáng',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        onTap: () => _showNotImplemented(context, 'Đổi giao diện'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Support & logout
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildMenuItem(
                        icon: Icons.support_agent_outlined,
                        iconColor: Colors.blue,
                        label: 'Hỗ trợ',
                        onTap: () => _showNotImplemented(context, 'Hỗ trợ'),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.info_outline,
                        iconColor: AppTheme.textSecondary,
                        label: 'Về chúng tôi',
                        onTap: () => _showNotImplemented(context, 'Về chúng tôi'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Logout button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmLogout(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFFEE2E2)),
                      ),
                    ),
                    icon: const Icon(Icons.logout, size: 20),
                    label: const Text(
                      'Đăng xuất',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // App version
                const Text(
                  'Version 1.0.0',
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
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final user = authState is AuthAuthenticated ? authState.user : null;
        final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'Người dùng';
        final email = user?.email ?? '';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _initials(name),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (email.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  email,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ],
              const SizedBox(height: 8),
              _buildPlanBadge(context),
            ],
          ),
        );
      },
    );
  }

  /// Huy hiệu hạng tài khoản. Trước đây luôn hiện "TÀI KHOẢN PREMIUM" bất kể thực tế.
  Widget _buildPlanBadge(BuildContext context) {
    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, state) {
        final subscription = state is SubscriptionLoaded ? state.subscription : null;
        final isPro = subscription?.isActive ?? false;

        if (!isPro) {
          return TextButton.icon(
            onPressed: () => context.push('/subscriptions'),
            icon: const Icon(Icons.star_border, size: 16),
            label: const Text('Tài khoản miễn phí — nâng cấp'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.textSecondary),
          );
        }

        final until = DateFormat('dd/MM/yyyy').format(subscription!.endDate.toLocal());

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF59E0B)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star, color: Color(0xFFF59E0B), size: 14),
              const SizedBox(width: 4),
              Text(
                '${subscription.planName.toUpperCase()} · đến $until',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF59E0B),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Chỉ là một lối vào — bấm vào mới mở màn "Ví Của Tôi" đầy đủ, giống hệt lối
  /// "Xem tất cả" ở trang chủ. Trước đây hiện thẳng danh sách ví ở đây, lặp lại đúng
  /// nội dung của màn kia ngay trên tab "Tài khoản".
  Widget _buildWalletsMenuItem(BuildContext context, WalletState state) {
    final count = state is WalletLoaded ? state.wallets.length : 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: _buildMenuItem(
        icon: Icons.account_balance_wallet_outlined,
        iconColor: AppTheme.primaryColor,
        label: 'Ví của tôi',
        trailing: Text(
          '$count ví',
          style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
        onTap: () => _openWalletOverview(context),
      ),
    );
  }

  Future<void> _openWalletOverview(BuildContext context) async {
    final homeState = context.read<HomeCubit>().state;
    final overview = homeState is HomeLoaded ? homeState.overview : null;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WalletOverviewPage(
          totalBalance: overview?.primaryBalance ?? 0,
          otherBalances: overview?.otherBalances ?? const [],
        ),
      ),
    );
    if (context.mounted) context.read<WalletCubit>().loadWallets();
  }

  /// Chữ cái đầu của tên, dùng làm ảnh đại diện khi chưa có avatar.
  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.take(1).toString().toUpperCase();

    return (parts[parts.length - 2].characters.take(1).toString() +
            parts.last.characters.take(1).toString())
        .toUpperCase();
  }

  void _showProfile(BuildContext context) {
    final state = context.read<AuthCubit>().state;
    final user = state is AuthAuthenticated ? state.user : null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thông tin tài khoản'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Họ tên: ${user?.name ?? '-'}'),
            const SizedBox(height: 4),
            Text('Email: ${user?.email ?? '-'}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
        ],
      ),
    );
  }

  Future<void> _showChangePassword(BuildContext context) async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final authCubit = context.read<AuthCubit>();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đổi mật khẩu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mật khẩu hiện tại'),
            ),
            TextField(
              controller: newController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mật khẩu mới (tối thiểu 6 ký tự)'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Đổi xong, mọi thiết bị sẽ phải đăng nhập lại.',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Đổi')),
        ],
      ),
    );

    if (submitted != true) return;

    try {
      await authCubit.changePassword(currentController.text, newController.text);
      AppLog.info('Đã đổi mật khẩu, hãy đăng nhập lại.');
    } catch (e) {
      AppLog.error('Không đổi được mật khẩu: $e');
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final authCubit = context.read<AuthCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Thoát khỏi tài khoản trên thiết bị này?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await authCubit.logout();
  }

  void _showNotImplemented(BuildContext context, String feature) {
    AppLog.info('$feature: chưa hỗ trợ trong bản này.');
  }

  /// Xuất toàn bộ giao dịch (mọi ví, mọi thời điểm) ra một file CSV rồi đưa qua hộp
  /// thoại chia sẻ của hệ điều hành — app không tự quản việc lưu vào đâu.
  Future<void> _exportCsv(BuildContext context) async {
    try {
      final wallets = await sl<WalletRepository>().getWallets();
      final currencyByWalletId = {for (final w in wallets) w.id: w.currency};
      final walletNameById = {for (final w in wallets) w.id: w.name};

      // Cache SQLite ở máy không lưu tên ví/danh mục trên chính bản ghi giao dịch (chỉ
      // giữ id), nên phải tự tra tên từ hai danh sách đầy đủ này thay vì đọc thẳng
      // field trên Transaction — đọc thẳng sẽ ra toàn cột rỗng.
      final categories = await sl<CategoryRepository>().getCategories();
      final categoryNameById = {for (final c in categories) c.id: c.name};

      // pageSize lớn vì đây là xuất toàn bộ lịch sử, không phải xem theo trang; API
      // không giới hạn pageSize nên một số lớn là đủ cho khối lượng giao dịch cá nhân.
      final transactions = await sl<TransactionRepository>().getTransactions(
        pageSize: 100000,
        forceRefresh: true,
      );

      if (transactions.isEmpty) {
        AppLog.info('Chưa có giao dịch nào để xuất.');
        return;
      }

      final csv = TransactionCsvExporter.build(
        transactions,
        currencyByWalletId,
        walletNameById: walletNameById,
        categoryNameById: categoryNameById,
      );
      final fileName =
          'giao-dich-${DateFormat('yyyyMMdd-HHmmss').format(DateTime.now())}.csv';

      await shareTextFile(fileName: fileName, content: csv, mimeType: 'text/csv');
      AppLog.info('Đã xuất ${transactions.length} giao dịch ra $fileName.');
    } catch (e) {
      AppLog.error('Không xuất được file CSV', e);
    }
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    Widget? trailing,
    int? badge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge.toString(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ?trailing,
            if (trailing == null && badge == null)
              const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      indent: 64,
      color: Color(0xFFF1F5F9),
    );
  }
}