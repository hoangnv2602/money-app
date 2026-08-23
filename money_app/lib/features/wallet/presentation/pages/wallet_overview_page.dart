import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/domain/entities/home_overview.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/requests/update_wallet_request.dart';
import '../cubit/wallet_cubit.dart';
import 'add_wallet_page.dart';
import 'wallet_detail_page.dart';

/// Màn hình đầy đủ "Ví Của Tôi", thay cho bottomsheet trước đây khi bấm "Xem tất cả"
/// ở trang chủ. Dùng theme sáng mặc định của app — bản màu tối sẽ làm riêng khi app có
/// chế độ dark mode thật sự, không gắn cứng ở đây trước.
///
/// [totalBalance] và [otherBalances] lấy thẳng từ [HomeCubit] (đã tính đúng theo loại
/// tiền và tôn trọng ví bị loại khỏi tổng) thay vì tự cộng lại ở đây — cộng lại là lặp
/// đúng lỗi mà `TransactionTotalsDto` đã né: cộng nhầm hai loại tiền với nhau.
class WalletOverviewPage extends StatelessWidget {
  final double totalBalance;
  final List<CurrencyTotal> otherBalances;

  const WalletOverviewPage({
    super.key,
    required this.totalBalance,
    this.otherBalances = const [],
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WalletCubit>()..loadWallets(),
      child: _WalletOverviewContent(
        totalBalance: totalBalance,
        otherBalances: otherBalances,
      ),
    );
  }
}

class _WalletOverviewContent extends StatefulWidget {
  final double totalBalance;
  final List<CurrencyTotal> otherBalances;

  const _WalletOverviewContent({
    required this.totalBalance,
    required this.otherBalances,
  });

  @override
  State<_WalletOverviewContent> createState() => _WalletOverviewContentState();
}

class _WalletOverviewContentState extends State<_WalletOverviewContent> {
  static const _background = AppTheme.backgroundColor;
  static const _cardBackground = Colors.white;
  static const _cardBorder = Color(0xFFE2E8F0);
  static const _pillBackground = Color(0xFFF1F5F9);
  static const _dividerColor = Color(0xFFF1F5F9);
  static const _textPrimary = AppTheme.textPrimary;
  static const _textSecondary = AppTheme.textSecondary;
  static const _checkBlue = AppTheme.primaryColor;
  static const _actionGreen = AppTheme.successColor;

  bool _editMode = false;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.decimalPattern();

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: BlocBuilder<WalletCubit, WalletState>(
                builder: (context, state) {
                  final wallets = state is WalletLoaded ? state.wallets : const <Wallet>[];
                  final counted = wallets.where((w) => !w.excludeFromTotal).toList();
                  final excluded = wallets.where((w) => w.excludeFromTotal).toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _buildTotalCard(currency),
                      const SizedBox(height: 24),
                      _buildSectionLabel('TÍNH VÀO TỔNG'),
                      const SizedBox(height: 8),
                      _buildWalletsCard(counted, currency),
                      if (excluded.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _buildSectionLabel('KHÔNG TÍNH VÀO TỔNG'),
                        const SizedBox(height: 8),
                        _buildWalletsCard(excluded, currency),
                      ],
                      const SizedBox(height: 24),
                      _buildActionsCard(context),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          _buildPill(
            label: 'Đóng',
            onTap: () => Navigator.pop(context),
          ),
          const Spacer(),
          const Text(
            'Ví Của Tôi',
            style: TextStyle(color: _textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _showAboutTotal,
            child: Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(color: _pillBackground, shape: BoxShape.circle),
              child: const Icon(Icons.info_outline, color: _textPrimary, size: 18),
            ),
          ),
          _buildPill(
            label: _editMode ? 'Xong' : 'Sửa',
            onTap: () => setState(() => _editMode = !_editMode),
          ),
        ],
      ),
    );
  }

  Widget _buildPill({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: _pillBackground, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: const TextStyle(color: _textPrimary, fontSize: 14)),
      ),
    );
  }

  Widget _buildTotalCard(NumberFormat currency) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: AppTheme.primaryColor.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: const Icon(Icons.public, color: AppTheme.primaryColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tổng cộng',
                  style: TextStyle(color: _textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '${currency.format(widget.totalBalance)} ₫',
                  style: const TextStyle(color: _textSecondary, fontSize: 14),
                ),
                // Ví ngoại tệ không quy đổi được nên hiện thành dòng riêng, cùng cách
                // BalanceCard làm ở trang chủ.
                if (widget.otherBalances.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      widget.otherBalances
                          .map((b) => '${currency.format(b.total)} ${b.currency}')
                          .join('  •  '),
                      style: const TextStyle(color: _textSecondary, fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: _checkBlue, size: 22),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: const TextStyle(
          color: _textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildWalletsCard(List<Wallet> wallets, NumberFormat currency) {
    if (wallets.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cardBorder),
        ),
        child: const Text('Chưa có ví nào', style: TextStyle(color: _textSecondary)),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: [
          for (var i = 0; i < wallets.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 68, color: _dividerColor),
            _buildWalletRow(wallets[i], currency),
          ],
        ],
      ),
    );
  }

  Widget _buildWalletRow(Wallet wallet, NumberFormat currency) {
    final unit = wallet.currency == 'VND' ? '₫' : wallet.currency;

    return GestureDetector(
      onTap: _editMode ? null : () => _openWalletDetail(context, wallet),
      onLongPress: () => _confirmDelete(wallet),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: _walletColor(wallet), shape: BoxShape.circle),
              child: Icon(_walletIcon(wallet.walletType), color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                wallet.name,
                style: const TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            if (_editMode)
              Switch(
                value: !wallet.excludeFromTotal,
                activeTrackColor: _actionGreen,
                onChanged: (value) => context
                    .read<WalletCubit>()
                    .updateWallet(wallet.id, UpdateWalletRequest(excludeFromTotal: !value)),
              )
            else
              Text(
                '${currency.format(wallet.balance)} $unit',
                style: const TextStyle(color: _textPrimary, fontSize: 15),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: [
          _buildActionRow(
            icon: Icons.add,
            label: 'Thêm ví',
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddWalletPage()));
              if (context.mounted) context.read<WalletCubit>().loadWallets();
            },
          ),
          const Divider(height: 1, indent: 68, color: _dividerColor),
          _buildActionRow(
            icon: Icons.link,
            label: 'Liên kết dịch vụ',
            // Liên kết ví ngân hàng nằm sẵn trong luồng thêm ví (loại "Ngân hàng"),
            // kèm màn hỏi thanh toán nếu chưa có gói — không lặp lại logic đó ở đây.
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddWalletPage()));
              if (context.mounted) context.read<WalletCubit>().loadWallets();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(color: _actionGreen, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: _actionGreen, fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Color _walletColor(Wallet wallet) {
    try {
      return Color(int.parse(wallet.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      return _pillBackground;
    }
  }

  IconData _walletIcon(int walletType) => switch (walletType) {
        2 => Icons.account_balance,
        3 => Icons.account_balance_wallet,
        4 => Icons.savings_outlined,
        _ => Icons.payments_outlined,
      };

  void _showAboutTotal() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tổng cộng'),
        content: const Text(
          'Tổng số dư của các ví được tính vào tổng, không gồm ví bạn đã chọn loại khỏi '
          'tổng. Ví ngoại tệ hiện riêng vì app không quy đổi tỷ giá.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
        ],
      ),
    );
  }

  void _openWalletDetail(BuildContext context, Wallet wallet) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => WalletDetailPage(walletId: wallet.id)));
  }

  Future<void> _confirmDelete(Wallet wallet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xoá "${wallet.name}"?'),
        content: const Text(
          'Giao dịch đã ghi trong ví này vẫn được giữ lại, chỉ riêng ví bị xoá khỏi danh sách.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<WalletCubit>().deleteWallet(wallet.id);
    }
  }
}
