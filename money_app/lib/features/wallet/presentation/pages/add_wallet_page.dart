import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../subscription/domain/entities/subscription_categories.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/wallet_quota.dart';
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

  /// Liên kết ngân hàng chưa mở bán nên ẩn đi, chỉ ai đã được cấp gói mới thấy.
  bool _bankAvailable = false;

  int? _reachedLimit;

  @override
  void initState() {
    super.initState();
    _checkBankLinking();
    _checkLimit();
  }

  Future<void> _checkLimit() async {
    await for (final limit in watchWalletLimit()) {
      if (!mounted) return;
      setState(() => _reachedLimit = limit);
    }
  }

  /// Kiểm tra thẳng qua repository thay vì đọc trạng thái đã tải sẵn của một
  /// [SubscriptionCubit]: gói có thể vừa được admin cấp, đọc cache cũ sẽ
  /// giấu nhầm với người đang có gói.
  Future<void> _checkBankLinking() async {
    try {
      final subscription = await sl<SubscriptionRepository>()
          .getSubscription(category: SubscriptionCategories.bankLinking);
      if (mounted && (subscription?.isActive ?? false)) setState(() => _bankAvailable = true);
    } catch (e) {
      // Mất mạng thì vẫn tạo được các loại ví khác, không cần báo lỗi ở đây.
      AppLog.info('Chưa kiểm tra được gói liên kết ngân hàng: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Text(l10n.close, style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l10n.addWalletTitle),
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
            if (_reachedLimit case final limit?) FormErrorBox(l10n.freePlanWalletLimit(limit)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  _buildWalletTypeCard(
                    type: WalletType.cash,
                    title: l10n.walletTypeCash,
                    subtitle: l10n.walletTypeCashSubtitle,
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                  const SizedBox(height: 12),
                  if (_bankAvailable) ...[
                    _buildWalletTypeCard(
                      type: WalletType.bank,
                      title: l10n.walletTypeBank,
                      subtitle: l10n.walletTypeBankSubtitle,
                      icon: Icons.link,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _buildWalletTypeCard(
                    type: WalletType.eWallet,
                    title: l10n.walletTypeEWallet,
                    subtitle: l10n.walletTypeEWalletSubtitle,
                    icon: Icons.account_balance_wallet,
                  ),
                  const SizedBox(height: 12),
                  _buildWalletTypeCard(
                    type: WalletType.credit,
                    title: l10n.walletTypeCredit,
                    subtitle: l10n.walletTypeCreditSubtitle,
                    icon: Icons.credit_card,
                  ),
                  const SizedBox(height: 12),
                  _buildWalletTypeCard(
                    type: WalletType.savings,
                    title: l10n.walletTypeSavings,
                    subtitle: l10n.walletTypeSavingsSubtitle,
                    icon: Icons.savings_outlined,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSelectType(WalletType type) async {
    setState(() => _selectedType = type);
    await _openWalletForm(type);
  }

  /// Mở tiếp sheet form ví, chồng lên trên sheet chọn loại này — giống cách
  /// `main_page.dart` mở sheet "Thêm giao dịch" từ sheet chọn loại "Thêm mới".
  Future<void> _openWalletForm(WalletType type) async {
    await showFullScreenSheet(
      context: context,
      builder: (_) => WalletFormPage(walletType: type),
    );
    // Vừa tạo xong ví cuối cùng của hạn mức thì màn này phải khoá lại ngay.
    if (mounted) await _checkLimit();
  }

  Widget _buildWalletTypeCard({
    required WalletType type,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedType == type;

    return GestureDetector(
      onTap: _reachedLimit == null ? () => _onSelectType(type) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 96,
        decoration: isSelected
            ? AppTheme.cardDecoration.copyWith(
                border: Border.all(color: AppTheme.primaryColor, width: 1.5),
              )
            : AppTheme.cardDecoration,
        child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: AppTheme.primaryColor, size: 26),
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
                              color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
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
                    Icon(
                      Icons.chevron_right,
                      color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

}
