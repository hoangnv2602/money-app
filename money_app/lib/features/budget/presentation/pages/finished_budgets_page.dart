import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../category/domain/entities/category.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../budget_label.dart';
import '../widgets/budget_progress_row.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_card.dart';

/// Các ngân sách đã hết kỳ, gom theo tháng kết thúc.
class FinishedBudgetsPage extends StatefulWidget {
  final Map<String, Category> categories;

  const FinishedBudgetsPage({super.key, required this.categories});

  @override
  State<FinishedBudgetsPage> createState() => _FinishedBudgetsPageState();
}

class _FinishedBudgetsPageState extends State<FinishedBudgetsPage> {
  late Future<List<Budget>> _budgets = _load();

  Future<List<Budget>> _load() => sl<BudgetRepository>().getFinishedBudgets(DateTime.now());

  Future<void> _reload() async {
    final next = _load();
    setState(() {
      _budgets = next;
    });
    await next;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.finishedBudgets),
      ),
      body: FutureBuilder<List<Budget>>(
        future: _budgets,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return LoadError(
              title: AppException.from(snapshot.error!).message,
              onRetry: _reload,
            );
          }
          final budgets = snapshot.data;
          if (budgets == null) return const Center(child: CircularProgressIndicator());
          if (budgets.isEmpty) return EmptyState(icon: AppIcon.clock, message: l10n.noFinishedBudgets);

          final months = <(int, int), List<Budget>>{};
          for (final b in budgets) {
            months.putIfAbsent((b.endDate.year, b.endDate.month), () => []).add(b);
          }
          final groups = months.entries.toList();

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: groups.length,
              itemBuilder: (_, i) {
                final ((year, month), items) = (groups[i].key, groups[i].value);
                return _monthCard(l10n, l10n.monthSlashYear(month, year), items);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _monthCard(AppLocalizations l10n, String title, List<Budget> budgets) => AppCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            for (final budget in budgets) _row(l10n, budget),
          ],
        ),
      );

  Widget _row(AppLocalizations l10n, Budget budget) {
    final category = widget.categories[budget.categoryId];

    return BudgetProgressRow(
      budget: budget,
      name: budgetLabel(l10n, budget, widget.categories),
      icon: category?.icon,
      color: category == null ? AppTheme.primaryColor : parseCategoryColor(category.color),
    );
  }
}
