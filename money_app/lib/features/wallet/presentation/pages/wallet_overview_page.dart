import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_money_format.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../home/domain/entities/home_overview.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/requests/update_wallet_request.dart';
import '../cubit/wallet_cubit.dart';
import 'add_wallet_page.dart';
import 'wallet_detail_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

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
  static Color get _background => AppTheme.backgroundColor;
  static Color get _cardBackground => AppTheme.cardColor;
  static Color get _cardBorder => AppTheme.borderColor;
  static Color get _pillBackground => AppTheme.subtleColor;
  static Color get _dividerColor => AppTheme.subtleColor;
  static Color get _textPrimary => AppTheme.textPrimary;
  static Color get _textSecondary => AppTheme.textSecondary;
  static Color get _checkBlue => AppTheme.primaryColor;
  static Color get _actionGreen => AppTheme.successColor;

  bool _editMode = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(l10n),
            Expanded(
              child: BlocBuilder<WalletCubit, WalletState>(
                builder: (context, state) {
                  final wallets = state is WalletLoaded ? state.wallets : const <Wallet>[];
                  final counted = wallets.where((w) => !w.excludeFromTotal).toList();
                  final excluded = wallets.where((w) => w.excludeFromTotal).toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _buildTotalCard(l10n),
                      const SizedBox(height: 24),
                      _buildSectionLabel(l10n.countedTowardTotal),
                      const SizedBox(height: 8),
                      _buildWalletsCard(l10n, counted),
                      if (excluded.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _buildSectionLabel(l10n.notCountedTowardTotal),
                        const SizedBox(height: 8),
                        _buildWalletsCard(l10n, excluded),
                      ],
                      if (state is WalletLoaded && state.sharedWallets.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _buildSectionLabel(l10n.sharedWithMe),
                        const SizedBox(height: 8),
                        _buildWalletsCard(l10n, state.sharedWallets),
                      ],
                      const SizedBox(height: 24),
                      _buildActionsCard(context, l10n),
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

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          _buildPill(
            label: l10n.close,
            onTap: () => Navigator.pop(context),
          ),
          const Spacer(),
          Text(
            l10n.myWallets,
            style: TextStyle(color: _textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _showAboutTotal(l10n),
            child: Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(color: _pillBackground, shape: BoxShape.circle),
              child: Icon(Icons.info_outline, color: _textPrimary, size: 18),
            ),
          ),
          _buildPill(
            label: _editMode ? l10n.done : l10n.edit,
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
        child: Text(label, style: TextStyle(color: _textPrimary, fontSize: 14)),
      ),
    );
  }

  Widget _buildTotalCard(AppLocalizations l10n) {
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
            child: Icon(Icons.public, color: AppTheme.primaryColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.grandTotal,
                  style: TextStyle(color: _textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                MoneyText(
                  AppMoneyFormat.currency(widget.totalBalance, 'VND'),
                  style: TextStyle(color: _textSecondary, fontSize: 14),
                ),
                // Ví ngoại tệ không quy đổi được nên hiện thành dòng riêng, cùng cách
                // BalanceCard làm ở trang chủ.
                if (widget.otherBalances.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      widget.otherBalances
                          .map((b) => AppMoneyFormat.currency(b.total, b.currency))
                          .join('  •  '),
                      style: TextStyle(color: _textSecondary, fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
          Icon(Icons.check_circle, color: _checkBlue, size: 22),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: TextStyle(
          color: _textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildWalletsCard(AppLocalizations l10n, List<Wallet> wallets) {
    if (wallets.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cardBorder),
        ),
        child: Text(l10n.noWalletsYet, style: TextStyle(color: _textSecondary)),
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
            if (i > 0) Divider(height: 1, indent: 68, color: _dividerColor),
            _buildWalletRow(wallets[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildWalletRow(Wallet wallet) {

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _editMode ? null : () => _openWalletDetail(context, wallet),
      onLongPress: wallet.isShared ? null : () => _confirmDelete(wallet),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    wallet.name,
                    style: TextStyle(
                        color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  if (wallet.isShared)
                    Text(
                      AppLocalizations.of(context)!.walletOfOwner(wallet.ownerName ?? ''),
                      style: TextStyle(color: _textSecondary, fontSize: 13),
                    ),
                ],
              ),
            ),
            if (_editMode && !wallet.isShared)
              Switch(
                value: !wallet.excludeFromTotal,
                activeTrackColor: _actionGreen,
                onChanged: (value) => context
                    .read<WalletCubit>()
                    .updateWallet(wallet.id, UpdateWalletRequest(excludeFromTotal: !value)),
              )
            else
              MoneyText(
                maxShare: 0.45,
                AppMoneyFormat.currency(wallet.balance, wallet.currency),
                style: TextStyle(color: _textPrimary, fontSize: 15),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard(BuildContext context, AppLocalizations l10n) {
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
            label: l10n.addWallet,
            onTap: () async {
              await showFullScreenSheet(context: context, builder: (_) => const AddWalletPage());
              if (context.mounted) context.read<WalletCubit>().loadWallets();
            },
          ),
          Divider(height: 1, indent: 68, color: _dividerColor),
          _buildActionRow(
            icon: Icons.link,
            label: l10n.linkService,
            // Liên kết ví ngân hàng nằm sẵn trong luồng thêm ví (loại "Ngân hàng"),
            // kèm màn hỏi thanh toán nếu chưa có gói — không lặp lại logic đó ở đây.
            onTap: () async {
              await showFullScreenSheet(context: context, builder: (_) => const AddWalletPage());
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
              decoration: BoxDecoration(color: _actionGreen, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: _actionGreen, fontSize: 16, fontWeight: FontWeight.w500)),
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

  void _showAboutTotal(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.grandTotal),
        content: Text(l10n.grandTotalHelpText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.close)),
        ],
      ),
    );
  }

  void _openWalletDetail(BuildContext context, Wallet wallet) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => WalletDetailPage(walletId: wallet.id)));
  }

  Future<void> _confirmDelete(Wallet wallet) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteWalletTitle(wallet.name)),
        content: Text(l10n.deleteWalletMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<WalletCubit>().deleteWallet(wallet.id);
    }
  }
}
