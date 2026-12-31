import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/app_percent.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_calculator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/wallet.dart';
import '../cubit/wallet_cubit.dart';
import 'wallet_form_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

/// Danh sách mục tiêu tiết kiệm.
///
/// Không có entity Goal riêng: một ví tiết kiệm ([WalletType.savings]) đặt số tiền mục
/// tiêu (`targetAmount`) CHÍNH LÀ một mục tiêu — tiến độ lấy thẳng từ số dư của chính nó,
/// tính tại máy giống mọi số dư ví khác nên vẫn đúng khi không có mạng.
class SavingsGoalListPage extends StatefulWidget {
  const SavingsGoalListPage({super.key});

  @override
  State<SavingsGoalListPage> createState() => _SavingsGoalListPageState();
}

class _SavingsGoalListPageState extends State<SavingsGoalListPage> {
  late final WalletCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<WalletCubit>()..loadWallets();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _reload() => _cubit.loadWallets(forceRefresh: true);

  Future<void> _openForm([Wallet? wallet]) async {
    await showFullScreenSheet(
      context: context,
      builder: (_) => wallet == null
          ? const WalletFormPage(walletType: WalletType.savings, standalone: true)
          : WalletFormPage.edit(wallet),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<WalletCubit>.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppTheme.cardColor,
          elevation: 0,
          title: Text(
            l10n.savingsGoals,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<WalletCubit, WalletState>(
          builder: (context, state) {
            if (state is WalletLoading || state is WalletInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is WalletError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      l10n.couldNotLoadGoals,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _reload, child: Text(l10n.retry)),
                  ],
                ),
              );
            }

            final goals = state is WalletLoaded
                ? state.wallets.where((w) => w.isGoal).toList()
                : const <Wallet>[];
            if (goals.isEmpty) return _buildEmptyState(l10n);

            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: goals.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _buildGoalCard(l10n, goals[index]),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: Text(l10n.addGoal),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flag_outlined, size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            Text(
              l10n.noGoalsYet,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.goalExplanation,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add, size: 20),
              label: Text(l10n.createGoal),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(AppLocalizations l10n, Wallet wallet) {
    final currentAmount = Money.toStorage(wallet.balance);
    final targetAmount = Money.toStorage(wallet.targetAmount!);
    final remaining = FinanceCalculator.goalRemainingAmount(
      currentAmount: currentAmount,
      targetAmount: targetAmount,
    );
    final daysLeft = FinanceCalculator.goalDaysLeft(targetDate: wallet.targetDate, now: DateTime.now());
    final monthlyNeeded = FinanceCalculator.goalMonthlyContributionNeeded(
      remainingAmount: remaining,
      daysLeft: daysLeft,
    );
    final status = FinanceCalculator.goalStatus(remainingAmount: remaining, daysLeft: daysLeft);
    final percent = FinanceCalculator.goalProgressPercent(
      currentAmount: currentAmount,
      targetAmount: targetAmount,
    );

    final color = _statusColor(status);

    return InkWell(
      onTap: () => _openForm(wallet),
      onLongPress: () => _confirmDelete(wallet),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_statusIcon(status), color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    wallet.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusName(l10n, status),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (percent / 100).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: AppTheme.borderColor,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: MoneyText(
                    '${AppMoneyFormat.decimal(wallet.balance)} / '
                    '${AppMoneyFormat.currency(wallet.targetAmount!, wallet.currency)}',
                    style: TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  progressPercentText(percent),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
                ),
              ],
            ),
            if (_buildHint(l10n, status, remaining, daysLeft, monthlyNeeded, wallet.currency) case final hint?) ...[
              const SizedBox(height: 6),
              Text(hint, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }

  /// Dòng gợi ý: còn thiếu bao nhiêu, cần để dành mỗi tháng bao nhiêu, còn mấy ngày.
  String? _buildHint(
    AppLocalizations l10n,
    int status,
    int remaining,
    int? daysLeft,
    int? monthlyNeeded,
    String currency,
  ) {
    if (status == 2) return l10n.goalReached;

    final parts = <String>[l10n.goalStillNeeds(AppMoneyFormat.currency(Money.fromStorage(remaining), currency))];

    if (daysLeft != null) {
      parts.add(daysLeft < 0 ? l10n.goalOverdueBy(daysLeft.abs()) : l10n.goalDaysLeft(daysLeft));
    }

    if (monthlyNeeded != null) {
      parts.add(l10n.goalMonthlyNeeded(AppMoneyFormat.currency(Money.fromStorage(monthlyNeeded), currency)));
    }

    return parts.join(' • ');
  }

  Color _statusColor(int status) => switch (status) {
        2 => Colors.green,
        3 => Colors.red,
        _ => AppTheme.primaryColor,
      };

  IconData _statusIcon(int status) => switch (status) {
        2 => Icons.check_circle_outline,
        3 => Icons.warning_amber_rounded,
        _ => Icons.flag_outlined,
      };

  String _statusName(AppLocalizations l10n, int status) => switch (status) {
        2 => l10n.goalStatusCompleted,
        3 => l10n.goalStatusOverdue,
        _ => l10n.goalStatusInProgress,
      };

  Future<void> _confirmDelete(Wallet wallet) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteWalletTitle(wallet.name)),
        content: Text(l10n.deleteWalletMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await _cubit.deleteWallet(wallet.id);
  }
}
