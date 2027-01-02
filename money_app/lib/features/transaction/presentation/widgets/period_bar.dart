import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/sheet_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction_period.dart';

/// Hai mũi tên và tên kỳ ở giữa: kiểu chuyển kỳ duy nhất của app.
class PeriodStepper extends StatelessWidget {
  final String label;

  /// Khoảng ngày, chữ nhỏ ở dòng dưới, khi tên kỳ chưa nói rõ.
  final String? detail;
  final String previousTooltip;
  final String nextTooltip;

  /// Null = không còn kỳ nào về phía đó.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Null = tên kỳ không bấm được.
  final VoidCallback? onTap;

  const PeriodStepper({
    super.key,
    required this.label,
    this.detail,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.onPrevious,
    required this.onNext,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget arrow(IconData icon, String tooltip, VoidCallback? onPressed) => IconButton(
      tooltip: tooltip,
      icon: Icon(icon),
      color: AppTheme.textPrimary,
      disabledColor: AppTheme.textSecondary.withValues(alpha: 0.3),
      style: IconButton.styleFrom(
        backgroundColor: AppTheme.trackColor,
        disabledBackgroundColor: Colors.transparent,
        minimumSize: const Size(40, 40),
      ),
      onPressed: onPressed,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          arrow(Icons.chevron_left, previousTooltip, onPrevious),
          const SizedBox(width: 8),
          Expanded(
            child: Material(
              color: onTap == null ? Colors.transparent : AppTheme.trackColor,
              borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              label,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          if (onTap != null) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.expand_more, size: 18, color: AppTheme.textSecondary),
                          ],
                        ],
                      ),
                      if (detail case final detail?)
                        Text(detail, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          arrow(Icons.chevron_right, nextTooltip, onNext),
        ],
      ),
    );
  }
}

/// Thanh kỳ của Sổ giao dịch và các màn báo cáo: mũi tên sang kỳ kề, bấm vào tên kỳ để
/// nhảy thẳng tới một kỳ xa. Vuốt nội dung bên dưới cũng đổi kỳ.
class PeriodBar extends StatelessWidget {
  final PeriodMode mode;

  /// Chỉ số kỳ tăng dần về quá khứ, xem [TransactionPeriod].
  final int index;
  final int count;

  /// Kỳ mới nhất xem được; báo cáo không có kỳ Tương lai.
  final int firstIndex;
  final DateTimeRange? custom;
  final int firstWeekday;
  final ValueChanged<int> onSelected;

  /// Khoảng tuỳ chọn và "Tất cả" chỉ có đúng một kỳ, bấm vào là chọn lại khoảng.
  final VoidCallback onEditRange;

  const PeriodBar({
    super.key,
    required this.mode,
    required this.index,
    required this.count,
    this.firstIndex = TransactionPeriod.future,
    this.custom,
    this.firstWeekday = DateTime.monday,
    required this.onSelected,
    required this.onEditRange,
  });

  String _label(int index) => TransactionPeriod.label(
    mode,
    index,
    now: DateTime.now(),
    custom: custom,
    firstWeekday: firstWeekday,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (mode == PeriodMode.custom || mode == PeriodMode.all) return _buildSinglePeriod();

    final label = _label(index);
    final range = TransactionPeriod.range(
      mode,
      index,
      now: DateTime.now(),
      custom: custom,
      firstWeekday: firstWeekday,
    );
    final dates = switch (range) {
      // Tuần và kỳ lương lệch ngày đã ghi sẵn ngày trong tên.
      (start: final start?, end: final end?)
          when !DateUtils.isSameDay(start, end) && !label.contains(' - ') =>
        '${AppDateFormat.dayMonth(start)} - ${AppDateFormat.dayMonth(end)}',
      _ => null,
    };

    return PeriodStepper(
      label: label,
      detail: dates,
      previousTooltip: l10n.previousPeriod,
      nextTooltip: l10n.nextPeriod,
      onPrevious: index + 1 >= count ? null : () => onSelected(index + 1),
      onNext: index - 1 < firstIndex ? null : () => onSelected(index - 1),
      onTap: () => _choose(context, l10n),
    );
  }

  Widget _buildSinglePeriod() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Center(
      child: Material(
        color: AppTheme.trackColor,
        borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEditRange,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.date_range, size: 18, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _label(0),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.expand_more, size: 18, color: AppTheme.textSecondary),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _choose(BuildContext context, AppLocalizations l10n) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(l10n.timeRangeSheetTitle),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: count - firstIndex,
                itemBuilder: (_, row) {
                  final item = row + firstIndex;
                  return ListTile(
                    title: Text(_label(item), style: TextStyle(color: AppTheme.textPrimary)),
                    trailing: item == index
                        ? Icon(Icons.check, color: AppTheme.primaryColor)
                        : null,
                    onTap: () => Navigator.pop(sheet, item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) onSelected(picked);
  }
}
