import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/reminder.dart';
import '../cubit/reminder_cubit.dart';
import 'reminder_form_page.dart';

/// Danh sách nhắc nhở, chia hai nhóm: còn phải làm và đã xong.
///
/// App chưa đẩy thông báo ra ngoài — màn hình này là nơi duy nhất việc đến hạn hiện ra,
/// nên nhóm quá hạn được tô đỏ cho dễ thấy.
class ReminderListPage extends StatefulWidget {
  const ReminderListPage({super.key});

  @override
  State<ReminderListPage> createState() => _ReminderListPageState();
}

class _ReminderListPageState extends State<ReminderListPage> {
  late final ReminderCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<ReminderCubit>()..loadReminders();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _reload() => _cubit.loadReminders();

  Future<void> _openForm([Reminder? reminder]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReminderFormPage(reminder: reminder)),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReminderCubit>.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Nhắc nhở',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<ReminderCubit, ReminderState>(
          builder: (context, state) {
            if (state is ReminderLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ReminderError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
                    const SizedBox(height: 12),
                    const Text(
                      'Không tải được nhắc nhở',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _reload, child: const Text('Thử lại')),
                  ],
                ),
              );
            }

            if (state is! ReminderLoaded || state.reminders.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.pending.isNotEmpty) ...[
                    _buildSectionTitle('Cần làm', state.pending.length),
                    ...state.pending.map(_buildTile),
                  ],
                  if (state.done.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildSectionTitle('Đã xong', state.done.length),
                    ...state.done.map(_buildTile),
                  ],
                ],
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Thêm nhắc nhở'),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        '$title ($count)',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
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
            const Icon(Icons.notifications_none, size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            const Text(
              'Chưa có nhắc nhở nào',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ghi lại những việc đến hạn như đóng tiền nhà, trả nợ, xem lại ngân sách '
              '— mở app là thấy việc nào sắp tới.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Tạo nhắc nhở'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(Reminder reminder) {
    final color = _color(reminder);
    final done = !reminder.isPending;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Opacity(
        opacity: done ? 0.6 : 1,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          leading: IconButton(
            tooltip: reminder.isSent ? 'Bỏ đánh dấu' : 'Đánh dấu đã xong',
            icon: Icon(
              reminder.isSent
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: reminder.isSent ? Colors.green : color,
            ),
            onPressed: () => _cubit.toggleDone(reminder),
          ),
          title: Text(
            reminder.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: reminder.isSent ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                _whenLabel(reminder),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: reminder.isOverdue ? FontWeight.w600 : FontWeight.normal,
                  color: reminder.isOverdue ? Colors.red : AppTheme.textSecondary,
                ),
              ),
              if (reminder.message?.isNotEmpty == true)
                Text(
                  reminder.message!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: [
                  _buildChip(reminder.reminderTypeName, color),
                  if (reminder.relatedName != null)
                    _buildChip(reminder.relatedName!, AppTheme.textSecondary),
                ],
              ),
            ],
          ),
          trailing: const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Text(
              'Giữ để\nxoá',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
            ),
          ),
          isThreeLine: true,
          onTap: () => _openForm(reminder),
          onLongPress: () => _confirmDelete(reminder),
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  /// "Hôm nay 09:00", "Ngày mai 09:00", "Quá hạn 3 ngày — 12/08 09:00"...
  String _whenLabel(Reminder reminder) {
    final time = DateFormat('dd/MM HH:mm').format(reminder.remindAt);

    if (!reminder.isPending) return time;
    if (reminder.isOverdue) {
      final days = reminder.daysUntil.abs();
      return days == 0 ? 'Đã tới hạn — $time' : 'Quá hạn $days ngày — $time';
    }

    return switch (reminder.daysUntil) {
      0 => 'Hôm nay ${DateFormat('HH:mm').format(reminder.remindAt)}',
      1 => 'Ngày mai ${DateFormat('HH:mm').format(reminder.remindAt)}',
      final d when d <= 7 => 'Còn $d ngày — $time',
      _ => time,
    };
  }

  Color _color(Reminder reminder) {
    if (!reminder.isActive) return AppTheme.textSecondary;
    if (reminder.isOverdue) return Colors.red;
    return AppTheme.primaryColor;
  }

  Future<void> _confirmDelete(Reminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá nhắc nhở'),
        content: Text('Xoá "${reminder.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await _cubit.deleteReminder(reminder.id);
  }
}
