import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../budget/domain/entities/budget_overview.dart';
import '../../../budget/presentation/cubit/budget_cubit.dart';
import '../cubit/home_cubit.dart';

/// "Hôm nay còn được chi" — hạn mức còn lại của các ngân sách tháng chia đều cho những
/// ngày còn lại. Chưa đặt ngân sách tháng nào thì không hiện gì.
class DailyAllowanceCard extends StatefulWidget {
  /// Bấm vào thẻ thì mở tab Ngân sách.
  final VoidCallback onTap;

  const DailyAllowanceCard({super.key, required this.onTap});

  @override
  State<DailyAllowanceCard> createState() => _DailyAllowanceCardState();
}

class _DailyAllowanceCardState extends State<DailyAllowanceCard> {
  late final BudgetCubit _budgetCubit;

  @override
  void initState() {
    super.initState();
    _budgetCubit = sl<BudgetCubit>()..loadBudgets();
  }

  @override
  void dispose() {
    _budgetCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final homeState = context.watch<HomeCubit>().state;
    final currency = homeState is HomeLoaded ? homeState.overview.currency : FinanceService.defaultCurrency;

    return BlocBuilder<BudgetCubit, BudgetState>(
      bloc: _budgetCubit,
      builder: (context, state) {
        if (state is! BudgetLoaded) return const SizedBox.shrink();

        final allowance =
            BudgetOverview.dailyAllowance(state.budgets, currency, DateTime.now());
        if (allowance == null) return const SizedBox.shrink();

        final color = allowance.isOver ? AppTheme.errorColor : AppTheme.primaryColor;

        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Material(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            allowance.isOver
                                ? l10n.todayAllowanceOver
                                : l10n.todayAllowance,
                            style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              AppMoneyFormat.currency(
                                allowance.isOver
                                    ? allowance.remaining.abs()
                                    : allowance.perDay,
                                currency,
                              ),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.todayAllowanceBasis(allowance.daysLeft),
                            style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.today_outlined, color: color, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
