import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../subscription/domain/entities/subscription_categories.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../../subscription/presentation/pages/subscription_page.dart';
import '../../domain/entities/wallet.dart';
import '../cubit/wallet_cubit.dart';
import 'wallet_form_page.dart';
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
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Text(l10n.close, style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.addWalletTitle,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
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
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  _buildWalletTypeCard(
                    type: WalletType.cash,
                    title: l10n.walletTypeCash,
                    subtitle: l10n.walletTypeCashSubtitle,
                    icon: Icons.account_balance_wallet_outlined,
                    color: const Color(0xFF22C55E),
                  ),
                  const SizedBox(height: 12),
                  _buildWalletTypeCard(
                    type: WalletType.bank,
                    title: l10n.walletTypeBank,
                    subtitle: l10n.walletTypeBankSubtitle,
                    icon: Icons.link,
                    color: const Color(0xFF14B8A6),
                  ),
                  const SizedBox(height: 12),
                  _buildWalletTypeCard(
                    type: WalletType.eWallet,
                    title: l10n.walletTypeEWallet,
                    subtitle: l10n.walletTypeEWalletSubtitle,
                    icon: Icons.account_balance_wallet,
                    color: const Color(0xFFEC4899),
                  ),
                  const SizedBox(height: 12),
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
      await _openWalletForm(type);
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
      await _openWalletForm(type);
    } else {
      _showPaymentRequiredDialog();
    }
  }

  /// Mở tiếp sheet form ví, chồng lên trên sheet chọn loại này — giống cách
  /// `main_page.dart` mở sheet "Thêm giao dịch" từ sheet chọn loại "Thêm mới".
  Future<void> _openWalletForm(WalletType type) async {
    await showFullScreenSheet(
      context: context,
      builder: (_) => WalletFormPage(walletType: type),
    );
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 96,
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.08) : AppTheme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AppTheme.borderColor,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Vòng tròn trang trí phía sau — cùng màu với loại ví, chỉ để tạo chiều
              // sâu cho khối, không mang thông tin gì nên đặt alpha rất thấp.
              Positioned(
                right: -24,
                top: -30,
                child: _decorativeCircle(color, 90),
              ),
              Positioned(
                right: 30,
                bottom: -36,
                child: _decorativeCircle(color, 60),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: color, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? color : AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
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
                    const SizedBox(width: 8),
                    // Ví ngân hàng: đổi thành vòng xoay trong lúc chờ kiểm tra thanh
                    // toán, không thì bấm vào không thấy phản hồi gì suốt lúc chờ mạng.
                    isChecking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            Icons.chevron_right,
                            color: isSelected ? color : AppTheme.textSecondary.withValues(alpha: 0.5),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _decorativeCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.06),
      ),
    );
  }
}