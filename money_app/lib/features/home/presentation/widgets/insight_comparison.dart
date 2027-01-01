import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../../../transaction/domain/entities/transaction_totals.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../pages/report_page.dart';
import '../../../../core/widgets/money_text.dart';

/// Hai biểu đồ so sánh nhanh: tuần này với tuần trước, tháng này với tháng trước.
///
/// Tính hẳn tại máy qua [TransactionRepository.getTotals] (đọc SQLite, giống sổ giao
/// dịch) thay vì hỏi API — màn tổng quan vốn gọi mạng, nhưng widget này tách riêng để
/// vẫn xem được lúc mất mạng, và dùng chung đúng một cách tính với sổ giao dịch nên
/// không lệch số.
///
/// Chỉ là biểu đồ tham khảo: không tính tới ví bị loại khỏi tổng, không đổi số dư hay
/// các tổng khác đã lưu — xem "Ba quy tắc về tiền" ở CLAUDE.md.
class InsightComparison extends StatefulWidget {
  const InsightComparison({super.key});

  @override
  State<InsightComparison> createState() => _InsightComparisonState();
}

class _InsightComparisonState extends State<InsightComparison> {
  late Future<_InsightData> _future;
  StreamSubscription<void>? _changesSub;
  StreamSubscription<WeekStartDay>? _weekStartSub;

  @override
  void initState() {
    super.initState();
    _future = _load();

    // Ví/giao dịch đổi ở màn khác (thêm, sửa, xoá, đồng bộ) thì phải tính lại — không
    // có chỗ nghe này thì hai biểu đồ đứng yên cho tới khi mở lại app.
    _changesSub = sl<FinanceService>().watchChanges().listen((_) => _reload());

    // Đổi "Chọn ngày đầu tuần" ở Cài Đặt cũng phải tính lại kỳ tuần này/tuần trước —
    // app.dart build lại toàn app khi cubit này đổi, nhưng State ở đây không tự chạy
    // lại _load() chỉ vì build() chạy lại, phải tự nghe stream.
    _weekStartSub = sl<WeekStartCubit>().stream.listen((_) => _reload());
  }

  void _reload() {
    // Không gọi setState(() => _future = _load()) trực tiếp: dạng arrow trả về giá trị
    // của phép gán, tức là chính cái Future đó — Flutter ném lỗi ngay vì setState()
    // không được nhận một callback trả về Future.
    if (!mounted) return;
    setState(() {
      _future = _load();
    });
  }

  @override
  void dispose() {
    _changesSub?.cancel();
    _weekStartSub?.cancel();
    super.dispose();
  }

  Future<_InsightData> _load() async {
    final now = DateTime.now();
    final repository = sl<TransactionRepository>();
    final firstWeekday = sl<WeekStartCubit>().state.isoWeekday;

    final thisWeek = TransactionPeriod.range(
      PeriodMode.week,
      TransactionPeriod.current,
      now: now,
      firstWeekday: firstWeekday,
    );
    final lastWeek = TransactionPeriod.range(
      PeriodMode.week,
      TransactionPeriod.current + 1,
      now: now,
      firstWeekday: firstWeekday,
    );
    final thisMonth = TransactionPeriod.range(
      PeriodMode.month,
      TransactionPeriod.current,
      now: now,
    );
    final lastMonth = TransactionPeriod.range(
      PeriodMode.month,
      TransactionPeriod.current + 1,
      now: now,
    );

    final results = await Future.wait([
      repository.getTotals(startDate: thisWeek.start, endDate: thisWeek.end),
      repository.getTotals(startDate: lastWeek.start, endDate: lastWeek.end),
      repository.getTotals(startDate: thisMonth.start, endDate: thisMonth.end),
      repository.getTotals(startDate: lastMonth.start, endDate: lastMonth.end),
    ]);

    return _InsightData(
      thisWeek: results[0],
      lastWeek: results[1],
      thisMonth: results[2],
      lastMonth: results[3],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<_InsightData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;

        if (data == null) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ComparisonCard(
              mode: PeriodMode.week,
              title: l10n.insightWeekTitle,
              currentLabel: l10n.thisWeekLabel,
              previousLabel: l10n.lastWeekLabel,
              current: data.thisWeek,
              previous: data.lastWeek,
            ),
            const SizedBox(height: 16),
            _ComparisonCard(
              mode: PeriodMode.month,
              title: l10n.insightMonthTitle,
              currentLabel: l10n.thisMonthLabel,
              previousLabel: l10n.previousMonth,
              current: data.thisMonth,
              previous: data.lastMonth,
            ),
          ],
        );
      },
    );
  }
}

class _InsightData {
  final TransactionTotals thisWeek;
  final TransactionTotals lastWeek;
  final TransactionTotals thisMonth;
  final TransactionTotals lastMonth;

  const _InsightData({
    required this.thisWeek,
    required this.lastWeek,
    required this.thisMonth,
    required this.lastMonth,
  });
}

class _ComparisonCard extends StatelessWidget {
  final PeriodMode mode;
  final String title;
  final String currentLabel;
  final String previousLabel;
  final TransactionTotals current;
  final TransactionTotals previous;

  const _ComparisonCard({
    required this.mode,
    required this.title,
    required this.currentLabel,
    required this.previousLabel,
    required this.current,
    required this.previous,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReportPage(initialMode: mode)),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _showHelp(context, l10n),
                  child: Icon(
                    Icons.help_outline,
                    color: AppTheme.textSecondary,
                    size: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: AppTheme.textSecondary, size: 18),
              ],
            ),
            const SizedBox(height: 16),
            _MetricComparison(
              label: l10n.moneyIn,
              color: Colors.green,
              currentLabel: currentLabel,
              previousLabel: previousLabel,
              currentValue: current.income,
              previousValue: previous.income,
              currencyCode: current.currency,
              // Thu nhiều hơn kỳ trước là tin tốt, tô xanh.
              increaseIsGood: true,
            ),
            const SizedBox(height: 16),
            _MetricComparison(
              label: l10n.moneyOut,
              color: Colors.red,
              currentLabel: currentLabel,
              previousLabel: previousLabel,
              currentValue: current.expense,
              previousValue: previous.expense,
              currencyCode: current.currency,
              // Chi nhiều hơn kỳ trước là tin xấu, tô đỏ.
              increaseIsGood: false,
            ),
          ],
        ),
      ),
    );
  }

  void _showHelp(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(l10n.insightHelpText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}

/// Một cặp thanh ngang (kỳ này/kỳ trước) cho một chỉ số (tiền vào hoặc tiền ra), kèm
/// nhãn phần trăm thay đổi.
class _MetricComparison extends StatelessWidget {
  final String label;
  final Color color;
  final String currentLabel;
  final String previousLabel;
  final double currentValue;
  final double previousValue;
  final String currencyCode;
  final bool increaseIsGood;

  const _MetricComparison({
    required this.label,
    required this.color,
    required this.currentLabel,
    required this.previousLabel,
    required this.currentValue,
    required this.previousValue,
    required this.currencyCode,
    required this.increaseIsGood,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final maxValue = [
      currentValue,
      previousValue,
      1.0,
    ].reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            _buildChangeBadge(l10n),
          ],
        ),
        const SizedBox(height: 8),
        _bar(currentLabel, currentValue, maxValue, color, currencyCode),
        const SizedBox(height: 6),
        _bar(
          previousLabel,
          previousValue,
          maxValue,
          color.withValues(alpha: 0.35),
          currencyCode,
        ),
      ],
    );
  }

  Widget _buildChangeBadge(AppLocalizations l10n) {
    if (previousValue <= 0) {
      return Text(
        l10n.noPreviousPeriodToCompare,
        style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
      );
    }

    final change = (currentValue - previousValue) / previousValue * 100;
    final increased = change > 0;
    final isGood = increased == increaseIsGood;
    final badgeColor = change == 0
        ? AppTheme.textSecondary
        : (isGood ? Colors.green : Colors.red);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (change != 0)
          Icon(
            increased ? Icons.arrow_upward : Icons.arrow_downward,
            color: badgeColor,
            size: 12,
          ),
        const SizedBox(width: 2),
        Text(
          '${change.abs().toStringAsFixed(0)}%',
          style: TextStyle(
            color: badgeColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _bar(
    String periodLabel,
    double value,
    double maxValue,
    Color barColor,
    String currencyCode,
  ) {
    final fraction = maxValue <= 0 ? 0.0 : (value / maxValue).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            periodLabel,
            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 18,
                decoration: BoxDecoration(
                  color: AppTheme.subtleColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: fraction,
                child: Container(
                  height: 18,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 84,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: MoneyText(
              AppMoneyFormat.currency(value, currencyCode),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
