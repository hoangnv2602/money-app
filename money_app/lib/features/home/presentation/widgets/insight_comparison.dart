import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../../../transaction/domain/entities/transaction_totals.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../../transaction/presentation/pages/transaction_calendar_page.dart' show compactAmount;
import '../../../../l10n/app_localizations.dart';
import '../pages/report_page.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/money_text.dart';

/// Biểu đồ so sánh nhanh, hai tab: tuần này với tuần trước, tháng này với tháng trước.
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
  PeriodMode _mode = PeriodMode.week;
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

        final isWeek = _mode == PeriodMode.week;

        return _ComparisonCard(
          mode: _mode,
          title: isWeek ? l10n.insightWeekTitle : l10n.insightMonthTitle,
          currentLabel: isWeek ? l10n.thisWeekLabel : l10n.thisMonthLabel,
          previousLabel: isWeek ? l10n.lastWeekLabel : l10n.previousMonth,
          current: isWeek ? data.thisWeek : data.thisMonth,
          previous: isWeek ? data.lastWeek : data.lastMonth,
          onModeChanged: (mode) => setState(() => _mode = mode),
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
  final ValueChanged<PeriodMode> onModeChanged;

  const _ComparisonCard({
    required this.mode,
    required this.title,
    required this.currentLabel,
    required this.previousLabel,
    required this.current,
    required this.previous,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Chung một thang cho cả bốn cột, để tiền vào và tiền ra cũng so được với nhau.
    final maxValue = [current.income, previous.income, current.expense, previous.expense]
        .reduce(math.max);

    Widget metric(String label, Color color, double now, double before, bool increaseIsGood) =>
        Expanded(
          child: _MetricComparison(
            label: label,
            color: color,
            currentLabel: currentLabel,
            previousLabel: previousLabel,
            currentValue: now,
            previousValue: before,
            maxValue: maxValue,
            currencyCode: current.currency,
            increaseIsGood: increaseIsGood,
          ),
        );

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReportPage(initialMode: mode)),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: AppTheme.cardDecoration,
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
            FormSegments<PeriodMode>(
              options: [
                (PeriodMode.week, l10n.periodTypeWeek),
                (PeriodMode.month, l10n.periodTypeMonth),
              ],
              selected: mode,
              onSelected: onModeChanged,
              background: AppTheme.subtleColor,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thu nhiều hơn kỳ trước là tin tốt, chi nhiều hơn là tin xấu.
                metric(l10n.moneyIn, AppTheme.successColor, current.income, previous.income, true),
                const SizedBox(width: 16),
                metric(l10n.moneyOut, AppTheme.errorColor, current.expense, previous.expense, false),
              ],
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

/// Hai cột (kỳ trước, kỳ này) cho một chỉ số (tiền vào hoặc tiền ra), kèm phần trăm thay đổi.
class _MetricComparison extends StatelessWidget {
  static const _plotHeight = 110.0;

  final String label;
  final Color color;
  final String currentLabel;
  final String previousLabel;
  final double currentValue;
  final double previousValue;
  final double maxValue;
  final String currencyCode;
  final bool increaseIsGood;

  const _MetricComparison({
    required this.label,
    required this.color,
    required this.currentLabel,
    required this.previousLabel,
    required this.currentValue,
    required this.previousValue,
    required this.maxValue,
    required this.currencyCode,
    required this.increaseIsGood,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textScaler = MediaQuery.textScalerOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        _buildChange(l10n),
        const SizedBox(height: 12),
        // Hai biểu đồ cạnh nhau phải cao bằng nhau, không thì vạch đáy lệch theo cột cao nhất của mỗi bên.
        SizedBox(
          height: _plotHeight + 4 + textScaler.scale(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _column(previousValue, color.withValues(alpha: 0.35), textScaler, l10n.localeName),
              const SizedBox(width: 8),
              _column(currentValue, color, textScaler, l10n.localeName),
            ],
          ),
        ),
        Container(height: 1, color: AppTheme.borderColor),
        const SizedBox(height: 6),
        Row(
          children: [
            _periodLabel(previousLabel),
            const SizedBox(width: 8),
            _periodLabel(currentLabel),
          ],
        ),
      ],
    );
  }

  Widget _buildChange(AppLocalizations l10n) {
    Widget line(String text, Color color) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        );

    if (previousValue <= 0) return line('—', AppTheme.textSecondary);

    // Kỳ này chưa có gì: "giảm 100%" ngay mùng 1 không nói lên điều gì. Vẫn giữ chỗ cho dòng này,
    // không thì hai biểu đồ lệch nhau.
    if (currentValue <= 0) return line(' ', AppTheme.textSecondary);

    final change = (currentValue - previousValue) / previousValue * 100;
    final increased = change > 0;
    final color = change == 0
        ? AppTheme.textSecondary
        : (increased == increaseIsGood ? AppTheme.successColor : AppTheme.errorColor);
    final arrow = change == 0 ? '' : (increased ? '↑ ' : '↓ ');

    return line('$arrow${change.abs().toStringAsFixed(0)}%', color);
  }

  /// Cột hẹp: số từ hàng tỷ trở lên viết đủ thì phải thu nhỏ tới mức không đọc được.
  String _amount(double value, String language) {
    final full = AppMoneyFormat.currency(value, currencyCode);
    return full.length <= 14 ? full : compactAmount(value, language).replaceFirst('+', '');
  }

  Widget _column(double value, Color barColor, TextScaler textScaler, String language) {
    final height = maxValue <= 0 ? 0.0 : value / maxValue * _plotHeight;

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: textScaler.scale(16),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: MoneyText(
                _amount(value, language),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 36,
            // Khoản nhỏ cạnh khoản lớn vẫn phải thấy là có.
            height: value > 0 ? math.max(height, 3) : 0,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _periodLabel(String text) => Expanded(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      );
}
