import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../wallet/presentation/pages/wallet_detail_page.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Nhắc thẻ tín dụng còn nợ sắp tới hạn trả. Không có thẻ nào tới hạn thì không hiện gì.
class CreditDueBanner extends StatelessWidget {
  const CreditDueBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WalletCubit>().state;
    if (state is! WalletLoaded) return const SizedBox.shrink();

    final now = DateTime.now();
    return Column(
      children: [
        for (final wallet in state.wallets)
          if (wallet.creditDueInDays(now) case final days?) _buildCard(context, wallet, days),
      ],
    );
  }

  Widget _buildCard(BuildContext context, Wallet wallet, int days) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        color: AppTheme.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const AppIconTile(AppIcon.creditCard, size: 36),
          title: Text(
            '${wallet.name}: ${l10n.creditDueIn(days)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          subtitle: Text(
            l10n.creditOwedAmount(AppMoneyFormat.currency(wallet.owed, wallet.currency)),
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => WalletDetailPage(walletId: wallet.id)),
          ),
        ),
      ),
    );
  }
}
