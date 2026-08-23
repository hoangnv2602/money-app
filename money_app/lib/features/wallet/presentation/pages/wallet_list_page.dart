import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../subscription/presentation/cubit/subscription_cubit.dart';
import '../../domain/entities/wallet.dart';
import '../cubit/wallet_cubit.dart';
import '../../../device/presentation/pages/device_list_page.dart';
import '../../../goal/presentation/pages/goal_list_page.dart';
import '../../../reminder/presentation/pages/reminder_list_page.dart';
import 'add_wallet_page.dart';
import 'wallet_detail_page.dart';
import '../../../../core/utils/app_log.dart';

class WalletListPage extends StatelessWidget {
  const WalletListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<WalletCubit>()..loadWallets()),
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
                _buildWalletsCard(context, state),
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
                          MaterialPageRoute(builder: (_) => const GoalListPage()),
                        ),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.file_download_outlined,
                        iconColor: Colors.green,
                        label: 'Xuất file CSV',
                        onTap: () => _showNotImplemented(context, 'Xuất file CSV'),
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
            onPressed: () => _showNotImplemented(context, 'Nâng cấp gói'),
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

  /// Danh sách ví — màn này tên là "Tài khoản" nhưng trước đây không hề hiện ví nào.
  Widget _buildWalletsCard(BuildContext context, WalletState state) {
    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);
    final wallets = state is WalletLoaded ? state.wallets : <Wallet>[];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                const Text(
                  'Ví của tôi',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${wallets.length} ví',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          if (state is WalletLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (wallets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Chưa có ví nào', style: TextStyle(color: AppTheme.textSecondary)),
            )
          else
            ...wallets.map((w) => _buildWalletRow(context, w, format)),
          const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
          _buildMenuItem(
            icon: Icons.add,
            iconColor: AppTheme.successColor,
            label: 'Thêm ví mới',
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddWalletPage()),
              );
              if (context.mounted) context.read<WalletCubit>().loadWallets();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWalletRow(BuildContext context, Wallet wallet, NumberFormat format) {
    final unit = wallet.currency == 'VND' ? 'đ' : wallet.currency;

    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WalletDetailPage(walletId: wallet.id)),
        );
        if (context.mounted) context.read<WalletCubit>().loadWallets();
      },
      child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_walletIcon(wallet.walletType),
                color: AppTheme.primaryColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      wallet.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (wallet.isDefault) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.star, size: 12, color: Color(0xFFF59E0B)),
                    ],
                  ],
                ),
                if (wallet.excludeFromTotal)
                  const Text(
                    'Không tính vào tổng',
                    style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  ),
              ],
            ),
          ),
          Text(
            '${format.format(wallet.balance)} $unit',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: wallet.balance < 0 ? Colors.red : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
      ),
    );
  }

  IconData _walletIcon(int walletType) => switch (walletType) {
        2 => Icons.account_balance,
        3 => Icons.account_balance_wallet,
        4 => Icons.savings_outlined,
        _ => Icons.payments_outlined,
      };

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