import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/goal.dart';
import '../cubit/goal_cubit.dart';
import 'goal_form_page.dart';

/// Danh sách mục tiêu tiết kiệm.
///
/// Tiến độ của mỗi mục tiêu là số dư ví gắn kèm, do server tính — bỏ tiền vào ví là
/// mục tiêu tự nhích lên, không cần thao tác riêng.
class GoalListPage extends StatefulWidget {
  const GoalListPage({super.key});

  @override
  State<GoalListPage> createState() => _GoalListPageState();
}

class _GoalListPageState extends State<GoalListPage> {
  late final GoalCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<GoalCubit>()..loadGoals();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _reload() => _cubit.loadGoals();

  Future<void> _openForm([Goal? goal]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GoalFormPage(goal: goal)),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GoalCubit>.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Mục tiêu tiết kiệm',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<GoalCubit, GoalState>(
          builder: (context, state) {
            if (state is GoalLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is GoalError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
                    const SizedBox(height: 12),
                    const Text(
                      'Không tải được mục tiêu',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _reload, child: const Text('Thử lại')),
                  ],
                ),
              );
            }

            final goals = state is GoalLoaded ? state.goals : const <Goal>[];
            if (goals.isEmpty) return _buildEmptyState();

            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: goals.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _buildGoalCard(goals[index]),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Thêm mục tiêu'),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.flag_outlined, size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            const Text(
              'Chưa có mục tiêu nào',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Đặt mục tiêu như "mua xe", "quỹ dự phòng" và gắn với một ví — '
              'tiến độ tự cập nhật theo số dư ví đó.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Tạo mục tiêu'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(Goal goal) {
    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);
    final unit = goal.currency == 'VND' ? 'đ' : goal.currency;
    final color = _statusColor(goal);

    return InkWell(
      onTap: () => _openForm(goal),
      onLongPress: () => _confirmDelete(goal),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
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
                  child: Icon(_statusIcon(goal), color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        goal.walletName ?? 'Chưa gắn ví',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    goal.statusName,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (goal.progressPercent / 100).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${format.format(goal.currentAmount)} / ${format.format(goal.targetAmount)} $unit',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                ),
                Text(
                  '${goal.progressPercent.toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
                ),
              ],
            ),
            if (_buildHint(goal, format, unit) case final hint?) ...[
              const SizedBox(height: 6),
              Text(
                hint,
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Dòng gợi ý: còn thiếu bao nhiêu, cần để dành mỗi tháng bao nhiêu, còn mấy ngày.
  String? _buildHint(Goal goal, NumberFormat format, String unit) {
    if (goal.isCompleted) return 'Đã đạt mục tiêu 🎉';
    if (goal.isCancelled) return null;

    final parts = <String>['còn thiếu ${format.format(goal.remainingAmount)} $unit'];

    if (goal.daysLeft != null) {
      parts.add(goal.daysLeft! < 0
          ? 'quá hạn ${goal.daysLeft!.abs()} ngày'
          : 'còn ${goal.daysLeft} ngày');
    }

    if (goal.monthlyContributionNeeded != null) {
      parts.add('cần ${format.format(goal.monthlyContributionNeeded)} $unit/tháng');
    }

    return parts.join(' • ');
  }

  Color _statusColor(Goal goal) {
    if (goal.isCompleted) return Colors.green;
    if (goal.isExpired) return Colors.red;
    if (goal.isCancelled) return AppTheme.textSecondary;
    return AppTheme.primaryColor;
  }

  IconData _statusIcon(Goal goal) {
    if (goal.isCompleted) return Icons.check_circle_outline;
    if (goal.isExpired) return Icons.warning_amber_rounded;
    if (goal.isCancelled) return Icons.block;
    return Icons.flag_outlined;
  }

  Future<void> _confirmDelete(Goal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá mục tiêu'),
        content: Text('Xoá "${goal.name}"? Số tiền trong ví không bị ảnh hưởng.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await _cubit.deleteGoal(goal.id);
  }
}
