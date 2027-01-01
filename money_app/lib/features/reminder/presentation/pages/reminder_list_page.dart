import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_date_format.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../domain/entities/reminder.dart';
import '../cubit/reminder_cubit.dart';
import 'reminder_form_page.dart';
import '../../../../l10n/app_localizations.dart';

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
    await showFullScreenSheet(
      context: context,
      builder: (_) => ReminderFormPage(reminder: reminder),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<ReminderCubit>.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppTheme.cardColor,
          elevation: 0,
          title: Text(
            l10n.remindersTitle,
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
                    Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      l10n.couldNotLoadReminders,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _reload, child: Text(l10n.retry)),
                  ],
                ),
              );
            }

            if (state is! ReminderLoaded || state.reminders.isEmpty) {
              return _buildEmptyState(l10n);
            }

            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.pending.isNotEmpty) ...[
                    _buildSectionTitle(l10n.sectionCount(l10n.toDoSection, state.pending.length)),
                    ...state.pending.map((r) => _buildTile(l10n, r)),
                  ],
                  if (state.done.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildSectionTitle(l10n.sectionCount(l10n.doneSection, state.done.length)),
                    ...state.done.map((r) => _buildTile(l10n, r)),
                  ],
                ],
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: Text(l10n.addReminder),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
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
            Icon(Icons.notifications_none, size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            Text(
              l10n.noRemindersYet,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.reminderListExplanation,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add, size: 20),
              label: Text(l10n.createReminderAction),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(AppLocalizations l10n, Reminder reminder) {
    final color = _color(reminder);
    final done = !reminder.isPending;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Opacity(
        opacity: done ? 0.6 : 1,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          leading: IconButton(
            tooltip: reminder.isSent ? l10n.unmark : l10n.markDone,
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
                _whenLabel(l10n, reminder),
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
                  _buildChip(Reminder.typeNameOf(reminder.reminderType), color),
                  if (reminder.relatedName != null)
                    _buildChip(reminder.relatedName!, AppTheme.textSecondary),
                ],
              ),
            ],
          ),
          trailing: Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Text(
              l10n.holdToDeleteMultiline,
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
  String _whenLabel(AppLocalizations l10n, Reminder reminder) {
    final time = '${AppDateFormat.dayMonth(reminder.remindAt)} '
        '${DateFormat('HH:mm').format(reminder.remindAt)}';

    if (!reminder.isPending) return time;
    if (reminder.isOverdue) {
      final days = reminder.daysUntil.abs();
      return days == 0 ? l10n.dueNow(time) : l10n.overdueDays(days, time);
    }

    return switch (reminder.daysUntil) {
      0 => l10n.todayAt(DateFormat('HH:mm').format(reminder.remindAt)),
      1 => l10n.tomorrowAt(DateFormat('HH:mm').format(reminder.remindAt)),
      final d when d <= 7 => l10n.daysLeftDash(d, time),
      _ => time,
    };
  }

  Color _color(Reminder reminder) {
    if (!reminder.isActive) return AppTheme.textSecondary;
    if (reminder.isOverdue) return Colors.red;
    return AppTheme.primaryColor;
  }

  Future<void> _confirmDelete(Reminder reminder) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteReminderTitle),
        content: Text(l10n.deleteReminderConfirmMessage(reminder.title)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await _cubit.deleteReminder(reminder.id);
  }
}
