import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../subscription/domain/entities/subscription_categories.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../../subscription/presentation/pages/subscription_page.dart';
import '../../domain/entities/wallet.dart';
import '../cubit/wallet_cubit.dart';
import '../../../../l10n/app_localizations.dart';

class AddWalletPage extends StatelessWidget {
  const AddWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WalletCubit>(),
      child: const _AddWalletPageContent(),
    );
  }
}

class _AddWalletPageContent extends StatefulWidget {
  const _AddWalletPageContent();

  @override
  State<_AddWalletPageContent> createState() => _AddWalletPageContentState();
}

class _AddWalletPageContentState extends State<_AddWalletPageContent> {
  WalletType? _selectedType;

  /// Đang chờ kết quả kiểm tra thanh toán — chặn bấm thêm lần trong lúc chờ mạng.
  bool _checkingPayment = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Text(l10n.close, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.addWalletTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.chooseWalletType,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: [
                  _buildWalletTypeCard(
                    type: WalletType.cash,
                    title: l10n.walletTypeCash,
                    subtitle: l10n.walletTypeCashSubtitle,
                    icon: Icons.account_balance_wallet_outlined,
                    color: const Color(0xFF22C55E),
                  ),
                  _buildWalletTypeCard(
                    type: WalletType.bank,
                    title: l10n.walletTypeBank,
                    subtitle: l10n.walletTypeBankSubtitle,
                    icon: Icons.link,
                    color: const Color(0xFF14B8A6),
                  ),
                  _buildWalletTypeCard(
                    type: WalletType.eWallet,
                    title: l10n.walletTypeEWallet,
                    subtitle: l10n.walletTypeEWalletSubtitle,
                    icon: Icons.account_balance_wallet,
                    color: const Color(0xFFEC4899),
                  ),
                  _buildWalletTypeCard(
                    type: WalletType.savings,
                    title: l10n.walletTypeSavings,
                    subtitle: l10n.walletTypeSavingsSubtitle,
                    icon: Icons.savings_outlined,
                    color: const Color(0xFFEF4444),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ví ngân hàng là ví liên kết, tính phí hàng tháng — không cho tạo miễn phí.
  ///
  /// Kiểm tra thẳng qua repository thay vì đọc trạng thái đã tải sẵn của một
  /// [SubscriptionCubit]: người dùng có thể vừa thanh toán ở màn khác rồi quay lại
  /// đây, đọc cache cũ sẽ chặn nhầm người đã trả tiền.
  Future<void> _onSelectType(WalletType type) async {
    if (type != WalletType.bank) {
      setState(() => _selectedType = type);
      context.push('/wallet-form', extra: type);
      return;
    }

    if (_checkingPayment) return;
    setState(() => _checkingPayment = true);

    final subscription = await sl<SubscriptionRepository>()
        .getSubscription(category: SubscriptionCategories.bankLinking);

    if (!mounted) return;
    setState(() => _checkingPayment = false);

    if (subscription?.isActive ?? false) {
      setState(() => _selectedType = type);
      context.push('/wallet-form', extra: type);
    } else {
      _showPaymentRequiredDialog();
    }
  }

  void _showPaymentRequiredDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.upgradeRequiredTitle),
        content: Text(l10n.bankWalletUpgradeMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.later),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SubscriptionPage(
                    category: SubscriptionCategories.bankLinking,
                  ),
                ),
              );
            },
            child: Text(l10n.upgradePlan),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletTypeCard({
    required WalletType type,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedType == type;
    final isChecking = _checkingPayment && type == WalletType.bank;

    return GestureDetector(
      onTap: isChecking ? null : () => _onSelectType(type),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                // Ví ngân hàng: đổi thành vòng xoay trong lúc chờ kiểm tra thanh toán,
                // không thì bấm vào không thấy phản hồi gì suốt lúc chờ mạng.
                isChecking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.help_outline,
                        color: AppTheme.textSecondary.withValues(alpha: 0.5), size: 18),
              ],
            ),
            const Spacer(),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}