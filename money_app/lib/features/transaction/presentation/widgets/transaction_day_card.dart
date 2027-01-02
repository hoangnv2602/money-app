import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/category_glyph.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_group.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/widgets/app_card.dart';

/// Một ngày trong danh sách giao dịch. Dùng chung cho sổ giao dịch, kết quả tìm kiếm, lịch và
/// danh sách mở từ báo cáo: cùng một loại dữ liệu thì chỉ có một cách đọc.
class TransactionDayCard extends StatelessWidget {
  final DateTime date;
  final List<Transaction> transactions;
  final String Function(Transaction) currencyOf;
  final String? Function(Transaction) subtitleOf;
  final ValueChanged<Transaction> onTap;
  final ValueChanged<Transaction>? onLongPress;

  /// Ô chọn đứng trước mỗi dòng, chỉ có khi đang chọn nhiều.
  final Widget Function(Transaction)? leadingOf;

  /// Số dư cuối ngày, đã kèm đơn vị.
  final String? endBalance;

  const TransactionDayCard({
    super.key,
    required this.date,
    required this.transactions,
    required this.currencyOf,
    required this.subtitleOf,
    required this.onTap,
    this.onLongPress,
    this.leadingOf,
    this.endBalance,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = TextStyle(color: AppTheme.textSecondary, fontSize: 12);

    return _Card(
      headerOutside: true,
      header: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _dayLabel(context),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Tách theo loại tiền: cộng 40 USD với 65.000 đ là số vô nghĩa.
                  for (final MapEntry(key: currency, value: total)
                      in netByCurrency(transactions, currencyOf).entries)
                    _NetText(total, currency),
                ],
              ),
            ],
          ),
          if (endBalance case final balance?)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(AppLocalizations.of(context)!.endOfDayBalance, style: secondary),
                  ),
                  MoneyText(balance, maxShare: 0.6, style: secondary),
                ],
              ),
            ),
        ],
      ),
      rows: [
        for (final tx in transactions)
          TransactionRow(
            transaction: tx,
            currency: currencyOf(tx),
            subtitle: subtitleOf(tx),
            leading: leadingOf?.call(tx),
            onTap: () => onTap(tx),
            onLongPress: onLongPress == null ? null : () => onLongPress!(tx),
          ),
      ],
    );
  }

  String _dayLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final day = switch (DateUtils.dateOnly(date)) {
      final d when d == DateUtils.dateOnly(now) => l10n.todayShort,
      final d when d == DateTime(now.year, now.month, now.day - 1) => l10n.yesterdayShort,
      _ => DateFormat.EEEE(Localizations.localeOf(context).languageCode).format(date),
    };

    // Tìm kiếm ra cả khoản của năm cũ nên khi đó phải ghi năm.
    return '$day, ${date.year == now.year ? AppDateFormat.dayMonth(date) : AppDateFormat.date(date)}';
  }
}

/// Một danh mục khi xem sổ giao dịch theo danh mục.
class TransactionCategoryCard extends StatelessWidget {
  final TransactionGroup group;
  final String? Function(Transaction) subtitleOf;
  final ValueChanged<Transaction> onTap;
  final ValueChanged<Transaction>? onLongPress;
  final Widget Function(Transaction)? leadingOf;

  const TransactionCategoryCard({
    super.key,
    required this.group,
    required this.subtitleOf,
    required this.onTap,
    this.onLongPress,
    this.leadingOf,
  });

  @override
  Widget build(BuildContext context) {
    final first = group.transactions.first;

    return _Card(
      header: Row(
        children: [
          TransactionIcon(first),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  first.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  AppLocalizations.of(context)!.transactionCount(group.transactions.length),
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          _NetText(
            group.net,
            group.currency,
            neutral: first.isTransfer || first.isAdjustment,
          ),
        ],
      ),
      rows: [
        for (final tx in group.transactions)
          TransactionRow(
            transaction: tx,
            currency: group.currency,
            title: AppDateFormat.weekdayDate(tx.transactionDate, Localizations.localeOf(context).languageCode),
            showIcon: false,
            subtitle: subtitleOf(tx),
            leading: leadingOf?.call(tx),
            onTap: () => onTap(tx),
            onLongPress: onLongPress == null ? null : () => onLongPress!(tx),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget header;
  final List<Widget> rows;

  /// Tiêu đề nằm trên nền, chỉ các dòng mới nằm trong thẻ.
  final bool headerOutside;

  const _Card({required this.header, required this.rows, this.headerOutside = false});

  @override
  Widget build(BuildContext context) {
    final card = AppCard(
      child: Column(
        children: [
          if (!headerOutside) Padding(padding: const EdgeInsets.all(12), child: header),
          for (final (index, row) in rows.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                border: index == rows.length - 1
                    ? null
                    : Border(bottom: BorderSide(color: AppTheme.subtleColor)),
              ),
              child: row,
            ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: headerOutside
          ? Column(
              children: [
                Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: header),
                card,
              ],
            )
          : card,
    );
  }
}

class _NetText extends StatelessWidget {
  final double amount;
  final String currency;

  /// Chuyển ví và điều chỉnh số dư không phải thu cũng không phải chi.
  final bool neutral;

  const _NetText(this.amount, this.currency, {this.neutral = false});

  @override
  Widget build(BuildContext context) => MoneyText(
        AppMoneyFormat.signed(amount.abs(), currency, positive: amount >= 0),
        maxShare: 0.5,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: neutral
              ? AppTheme.textSecondary
              : (amount >= 0 ? AppTheme.successColor : AppTheme.textPrimary),
        ),
      );
}

class TransactionIcon extends StatelessWidget {
  final Transaction transaction;
  final double size;

  const TransactionIcon(this.transaction, {super.key, this.size = 40});

  static Color _colorOf(Transaction tx) {
    if (tx.categoryColor case final hex?) return parseCategoryColor(hex);

    return switch (tx.type) {
      TransactionType.income => AppTheme.successColor,
      TransactionType.expense => AppTheme.errorColor,
      TransactionType.debt || TransactionType.debtOut => Colors.orange,
      TransactionType.transferOut || TransactionType.transferIn => Colors.blueGrey,
      TransactionType.adjustmentIncrease || TransactionType.adjustmentDecrease => Colors.purple,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorOf(transaction);

    return transaction.isTransfer || transaction.isAdjustment
        ? AppIconTile(transaction.isTransfer ? AppIcon.transfer : AppIcon.adjust, size: size)
        : CategoryIconTile(transaction.categoryIcon, color: color, size: size);
  }
}

class TransactionRow extends StatelessWidget {
  final Transaction transaction;
  final String currency;

  /// Null = tên danh mục.
  final String? title;
  final String? subtitle;
  final bool showIcon;
  final Widget? leading;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const TransactionRow({
    super.key,
    required this.transaction,
    required this.currency,
    this.title,
    this.subtitle,
    this.showIcon = true,
    this.leading,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final isOutgoing = tx.type.isOutgoing;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            if (leading case final leading?) ...[leading, const SizedBox(width: 10)],
            if (showIcon) ...[TransactionIcon(tx), const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title ?? tx.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (subtitle case final text?) ...[
                    const SizedBox(height: 2),
                    Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            MoneyText(
              AppMoneyFormat.signed(tx.amount, currency, positive: !isOutgoing),
              maxShare: 0.45,
              style: TextStyle(
                // Khoản đứng ngoài thu chi để màu trung tính.
                color: tx.isTransfer || tx.isAdjustment || tx.excludeFromReport
                    ? AppTheme.textSecondary
                    : (isOutgoing ? AppTheme.textPrimary : AppTheme.successColor),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ai ghi khoản này. Null ở ví chỉ có mình ghi: dòng nào cũng "Bạn ghi" thì không nói thêm gì.
String? recorderLabel(AppLocalizations l10n, Transaction tx) => switch (tx.createdByName) {
      final name? => l10n.recordedBy(name),
      null => tx.hasOtherRecorders ? l10n.recordedByMe : null,
    };

/// Dòng nhỏ dưới tên: người ghi trong ví dùng chung (đứng đầu để ghi chú dài không cắt mất), ghi chú,
/// tên ví khi đang xem gộp.
String? transactionSubtitle(AppLocalizations l10n, Transaction tx, {required bool showWallet}) {
  final parts = [
    ?recorderLabel(l10n, tx),
    ?tx.subtitle,
    if (showWallet) ?tx.walletName,
  ];
  return parts.isEmpty ? null : parts.join(' • ');
}

/// Gom theo ngày, mới nhất lên đầu.
List<(DateTime, List<Transaction>)> groupByDay(Iterable<Transaction> transactions) {
  final groups = <DateTime, List<Transaction>>{};
  for (final tx in transactions) {
    groups.putIfAbsent(DateUtils.dateOnly(tx.transactionDate), () => []).add(tx);
  }
  return [for (final MapEntry(:key, :value) in groups.entries) (key, value)]
    ..sort((a, b) => b.$1.compareTo(a.$1));
}
