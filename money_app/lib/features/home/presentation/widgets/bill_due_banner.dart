import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../recurring_transaction/domain/entities/recurring_transaction.dart';
import '../../../recurring_transaction/domain/repositories/recurring_transaction_repository.dart';
import '../../../recurring_transaction/presentation/bill_labels.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Nhắc hoá đơn quá hạn hoặc sắp tới hạn. Nhiều hoá đơn thì gộp một thẻ để không đẩy cả màn
/// Tổng quan xuống dưới.
class BillDueBanner extends StatefulWidget {
  static const daysAhead = 3;

  final VoidCallback onOpen;

  const BillDueBanner({super.key, required this.onOpen});

  @override
  State<BillDueBanner> createState() => _BillDueBannerState();
}

class _BillDueBannerState extends State<BillDueBanner> {
  late final _bills = sl<RecurringTransactionRepository>().watchActiveBills();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<RecurringTransaction>>(
        stream: _bills,
        builder: (context, snapshot) {
          final now = DateTime.now();
          final due = (snapshot.data ?? const <RecurringTransaction>[])
              .where((b) => b.daysUntilDue(now) <= BillDueBanner.daysAhead)
              .toList();
          return due.isEmpty ? const SizedBox.shrink() : _buildCard(context, due, now);
        },
      );

  Widget _buildCard(BuildContext context, List<RecurringTransaction> due, DateTime now) {
    final l10n = AppLocalizations.of(context)!;
    final first = due.first;
    final days = first.daysUntilDue(now);
    final headline = days < 0
        ? '${first.description}: ${billWhen(l10n, days)}'
        : '${first.description}: ${l10n.creditDueIn(days)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        color: AppTheme.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const AppIconTile(AppIcon.bill, size: 36),
          title: Text(
            due.length == 1 ? headline : l10n.billsToPay(due.length),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          subtitle: Text(
            due.length == 1
                ? AppMoneyFormat.currency(first.amount, first.walletCurrency)
                : headline,
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          onTap: widget.onOpen,
        ),
      ),
    );
  }
}
