import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_page.dart';
import '../../../../core/widgets/plan_limit_box.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../subscription/domain/entities/subscription_categories.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/wallet_quota.dart';
import '../cubit/wallet_cubit.dart';
import 'wallet_form_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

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
      appBar: FormAppBar(l10n.chooseWalletType),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (_reachedLimit case final limit?)
            PlanLimitBox(
              l10n.freePlanWalletLimit(limit),
              margin: const EdgeInsets.only(bottom: 12),
            ),
          FormCard(children: [
            _buildType(
              type: WalletType.cash,
              title: l10n.walletTypeCash,
              subtitle: l10n.walletTypeCashSubtitle,
              icon: AppIcon.cash,
            ),
            const FormDivider(),
            if (_bankAvailable) ...[
              _buildType(
                type: WalletType.bank,
                title: l10n.walletTypeBank,
                subtitle: l10n.walletTypeBankSubtitle,
                icon: AppIcon.bank,
              ),
              const FormDivider(),
            ],
            _buildType(
              type: WalletType.eWallet,
              title: l10n.walletTypeEWallet,
              subtitle: l10n.walletTypeEWalletSubtitle,
              icon: AppIcon.eWallet,
            ),
            const FormDivider(),
            _buildType(
              type: WalletType.credit,
              title: l10n.walletTypeCredit,
              subtitle: l10n.walletTypeCreditSubtitle,
              icon: AppIcon.creditCard,
            ),
            const FormDivider(),
            _buildType(
              type: WalletType.savings,
              title: l10n.walletTypeSavings,
              subtitle: l10n.walletTypeSavingsSubtitle,
              icon: AppIcon.savings,
            ),
          ]),
        ],
      ),
    );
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

  Widget _buildType({
    required WalletType type,
    required String title,
    required String subtitle,
    required AppIcon icon,
  }) =>
      ListTile(
        enabled: _reachedLimit == null,
        onTap: () => _openWalletForm(type),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        horizontalTitleGap: 12,
        leading: AppIconTile(icon),
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      );

}
