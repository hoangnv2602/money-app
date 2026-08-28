import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/budget.dart';
import '../cubit/budget_cubit.dart';
import 'budget_form_page.dart';
import '../../../../l10n/app_localizations.dart';

class BudgetListPage extends StatefulWidget {
  const BudgetListPage({super.key});

  @override
  State<BudgetListPage> createState() => _BudgetListPageState();
}

class _BudgetListPageState extends State<BudgetListPage> {

  late final BudgetCubit _budgetCubit;

  @override
  void initState() {
    super.initState();
    // Gọi một lần; trước đây load hai lần liên tiếp (constructor + microtask).
    _budgetCubit = sl<BudgetCubit>()..loadBudgets();
  }

  @override
  void dispose() {
    _budgetCubit.close();
    super.dispose();
  }

  Future<void> _loadBudgets() => _budgetCubit.loadBudgets();

  /// Mở form ngân sách rồi nạp lại khi quay về — nếu không, ngân sách vừa tạo hoặc vừa
  /// sửa sẽ không xuất hiện cho tới lần mở màn hình sau.
  ///
  /// Truyền tháng đang xem xuống form: xem tháng sau rồi bấm thêm mà ngân sách rơi vào
  /// tháng hiện tại là sai.
  Future<void> _openBudgetForm({Budget? budget}) async {
    await context.push(
      '/budget-form',
      extra: BudgetFormArgs(
        budget: budget,
        month: _budgetCubit.month,
        year: _budgetCubit.year,
      ),
    );
    if (mounted) await _loadBudgets();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<BudgetCubit>.value(
      value: _budgetCubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text(
            l10n.budgetTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: AppTheme.textSecondary, size: 20),
              tooltip: l10n.reload,
              onPressed: _loadBudgets,
            ),
          ],
        ),
        body: Column(
          children: [
            _buildMonthNavigator(l10n),
            Expanded(child: _buildBody(l10n)),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthNavigator(AppLocalizations l10n) {
    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        final month = state is BudgetLoaded ? state.month : _budgetCubit.month;
        final year = state is BudgetLoaded ? state.year : _budgetCubit.year;

        return Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _budgetCubit.shiftMonth(-1),
                icon: const Icon(Icons.chevron_left, color: AppTheme.textSecondary),
                tooltip: l10n.previousMonth,
              ),
              Text(
                l10n.monthSlashYear(month, year),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                onPressed: () => _budgetCubit.shiftMonth(1),
                icon: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                tooltip: l10n.nextMonth,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        if (state is BudgetLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is BudgetError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                const SizedBox(height: 12),
                Text(
                  l10n.couldNotLoadBudgets,
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loadBudgets,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          );
        }

        if (state is BudgetLoaded) {
          if (state.budgets.isEmpty) {
            return _buildEmptyState(l10n);
          }
          return _buildBudgetContent(l10n, state.budgets);
        }

        return _buildEmptyState(l10n);
      },
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.pie_chart, size: 64, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          Text(
            l10n.noBudgetsYet,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.createBudgetToTrackSpending,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openBudgetForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: const Icon(Icons.add, size: 20),
            label: Text(l10n.createBudget),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetContent(AppLocalizations l10n, List<Budget> budgets) {
    // Gom theo loại tiền: một hạn mức 200 USD không cộng chung được với hạn mức VND.
    final groups = <String, List<Budget>>{};
    for (final b in budgets) {
      groups.putIfAbsent(b.currency, () => []).add(b);
    }

    final currencies = groups.keys.toList()..sort();

    return RefreshIndicator(
      onRefresh: _loadBudgets,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          for (final currency in currencies) ...[
            _buildCurrencySection(l10n, currency, groups[currency]!),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _openBudgetForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                l10n.createBudget,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildCurrencySection(AppLocalizations l10n, String currency, List<Budget> budgets) {
    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);
    final unit = currency == 'VND' ? 'đ' : currency;

    final totalBudget = budgets.fold<double>(0, (sum, b) => sum + b.amount);
    final totalSpent = budgets.fold<double>(0, (sum, b) => sum + b.spentAmount);
    final remaining = totalBudget - totalSpent;
    final progress = totalBudget > 0 ? totalSpent / totalBudget : 0.0;

    // Số ngày còn lại tính theo tháng đang xem, không phải luôn theo tháng hiện tại.
    final state = _budgetCubit.state;
    final month = state is BudgetLoaded ? state.month : DateTime.now().month;
    final year = state is BudgetLoaded ? state.year : DateTime.now().year;
    final now = DateTime.now();
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final isCurrentMonth = month == now.month && year == now.year;
    final daysLeft = isCurrentMonth ? daysInMonth - now.day : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_hasMultipleCurrencies(currency))
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(
              currency,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(100, 100),
                          painter: CircularProgressPainter(
                            progress: progress,
                            progressColor:
                                totalSpent > totalBudget ? Colors.red : AppTheme.primaryColor,
                            backgroundColor: const Color(0xFFE2E8F0),
                            strokeWidth: 8,
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${(progress * 100).toInt()}%',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              l10n.spentLabel,
                              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.totalLimit,
                          style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${format.format(totalBudget)} $unit',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildMiniStat(l10n.spentLabel, format.format(totalSpent), Colors.red),
                            const SizedBox(width: 16),
                            _buildMiniStat(
                              remaining < 0 ? l10n.overLimit : l10n.remaining,
                              format.format(remaining.abs()),
                              remaining < 0 ? Colors.red : Colors.green,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (isCurrentMonth) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppTheme.primaryColor, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        l10n.daysLeftInMonth(daysLeft),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.spendingByGroup,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ...budgets.map((budget) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildBudgetRow(l10n, budget, format, unit),
                  )),
            ],
          ),
        ),
      ],
    );
  }

  /// Chỉ hiện nhãn loại tiền khi người dùng có nhiều hơn một loại.
  bool _hasMultipleCurrencies(String _) {
    final state = _budgetCubit.state;
    if (state is! BudgetLoaded) return false;
    return state.byCurrency.length > 1;
  }

  Widget _buildBudgetRow(AppLocalizations l10n, Budget budget, NumberFormat format, String unit) {
    return InkWell(
      onTap: () => _openBudgetForm(budget: budget),
      onLongPress: () => _confirmDelete(budget),
      child: _buildCategoryProgressItem(
        l10n,
        // Tên danh mục là thứ người dùng nhận ra; tên ngân sách chỉ là nhãn tự đặt.
        name: budget.categoryName ?? budget.name,
        scope: budget.scopeLabel,
        spent: budget.spentAmount,
        budget: budget.amount,
        usagePercent: budget.usagePercent,
        isOverspent: budget.isOverspent,
        currencyFormat: format,
        unit: unit,
      ),
    );
  }

  Future<void> _confirmDelete(Budget budget) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteBudgetTitle),
        content: Text(l10n.deleteBudgetConfirmMessage(budget.categoryName ?? budget.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await _budgetCubit.deleteBudget(budget.id);
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }

  Widget _buildCategoryProgressItem(
    AppLocalizations l10n, {
    required String name,
    required String scope,
    required double spent,
    required double budget,
    required double usagePercent,
    required bool isOverspent,
    required NumberFormat currencyFormat,
    required String unit,
  }) {
    // Dùng % do server tính; chia ở client sẽ chia cho 0 khi hạn mức bằng 0.
    final progress = (usagePercent / 100).clamp(0.0, 1.0);
    final progressColor = isOverspent ? Colors.red : AppTheme.successColor;
    final difference = (spent - budget).abs();
    final differenceStr = currencyFormat.format(difference);

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: (isOverspent ? Colors.red : AppTheme.primaryColor).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isOverspent ? Icons.warning_amber_rounded : Icons.pie_chart,
            color: isOverspent ? Colors.red : AppTheme.primaryColor,
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          scope,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    isOverspent
                        ? l10n.overBudgetByAmount(differenceStr, unit)
                        : '${currencyFormat.format(spent)} / ${currencyFormat.format(budget)} $unit',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isOverspent ? Colors.red : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: progressColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  CircularProgressPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    this.strokeWidth = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.progressColor != progressColor;
  }
}