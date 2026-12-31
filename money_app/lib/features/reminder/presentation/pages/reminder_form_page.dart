import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_date_format.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../budget/presentation/cubit/budget_cubit.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../domain/entities/reminder.dart';
import '../cubit/reminder_cubit.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/note_editor_page.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/requests/create_reminder_request.dart';
import '../../domain/requests/update_reminder_request.dart';
import '../../../../l10n/app_localizations.dart';

/// Một lựa chọn trong danh sách bản ghi gắn kèm (ngân sách hoặc mục tiêu).
class _RelatedOption {
  final String id;
  final String name;

  const _RelatedOption(this.id, this.name);
}

/// Tạo/sửa lời nhắc.
class ReminderFormPage extends StatefulWidget {
  final Reminder? reminder;

  /// Điền sẵn khi mở từ màn khác, ví dụ sổ nợ. Chỉ dùng lúc tạo mới.
  final String? initialTitle;
  final DateTime? initialDate;

  const ReminderFormPage({super.key, this.reminder, this.initialTitle, this.initialDate});

  @override
  State<ReminderFormPage> createState() => _ReminderFormPageState();
}

class _ReminderFormPageState extends State<ReminderFormPage> {
  Map<int, String> _typesOf(AppLocalizations l10n) => <int, String>{
        2: l10n.typeBill,
        1: l10n.budgetTitle,
        3: l10n.goals,
        5: l10n.typeCustom,
      };

  late final ReminderCubit _cubit;

  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  int _type = 5;
  String? _relatedId;
  String? _relatedName;
  late DateTime _remindAt;
  bool _saving = false;

  bool get isEditing => widget.reminder != null;

  /// Chỉ hai loại này có danh sách để chọn; hoá đơn và tự đặt không gắn bản ghi nào.
  bool get _needsRelated => _type == 1 || _type == 3;

  @override
  void initState() {
    super.initState();
    _cubit = sl<ReminderCubit>();

    final reminder = widget.reminder;
    if (reminder != null) {
      _titleController.text = reminder.title;
      _messageController.text = reminder.message ?? '';
      _type = const {1, 2, 3, 5}.contains(reminder.reminderType) ? reminder.reminderType : 5;
      _relatedId = reminder.relatedId;
      _relatedName = reminder.relatedName;
      _remindAt = reminder.remindAt;
    } else {
      // Mặc định nhắc 9h sáng mai — giờ tròn dễ đọc hơn là "đúng lúc này ngày mai".
      final now = DateTime.now();
      final tomorrow = now.add(const Duration(days: 1));
      _remindAt = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9);
      _titleController.text = widget.initialTitle ?? '';

      if (widget.initialDate case final date?) {
        final morning = DateTime(date.year, date.month, date.day, 9);
        // Hạn đã qua thì nhắc vào lúc đó là không bao giờ nhắc.
        if (morning.isAfter(now)) _remindAt = morning;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _cubit.close();
    super.dispose();
  }

  bool get _canSave => !_saving && _titleController.text.trim().isNotEmpty;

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
            isEditing ? l10n.editReminder : l10n.newReminder,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(child: _buildForm(l10n)),
            _buildSaveBar(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormCard(children: [
            FormLabeledTextField(
              icon: Icons.edit_note_outlined,
              label: l10n.whatToRemind,
              controller: _titleController,
              hintText: l10n.whatToRemindHint,
              onChanged: (_) => setState(() {}),
            ),
          ]),
          const SizedBox(height: 16),
          FormCard(children: [
            FormFieldRow(
              icon: Icons.notes_outlined,
              label: l10n.note,
              value: _messageController.text.isEmpty ? l10n.noNoteYet : _messageController.text,
              valueColor: _messageController.text.isEmpty ? AppTheme.textSecondary : null,
              onTap: _showNoteEditor,
              trailing: _messageController.text.isEmpty
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _messageController.clear()),
                          child: Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                      ],
                    ),
            ),
          ]),
          const SizedBox(height: 16),
          _buildTypeSelector(l10n),
          const SizedBox(height: 16),
          FormCard(children: [
            FormFieldRow(
              icon: Icons.event_outlined,
              label: l10n.reminderDateLabel,
              value: AppDateFormat.weekdayDate(
                  _remindAt, Localizations.localeOf(context).languageCode),
              onTap: _pickDate,
            ),
            const FormDivider(),
            FormFieldRow(
              icon: Icons.schedule,
              label: l10n.reminderTimeLabel,
              value: DateFormat('HH:mm').format(_remindAt),
              onTap: _pickTime,
            ),
            if (_needsRelated) ...[
              const FormDivider(),
              FormFieldRow(
                icon: Icons.link,
                label: _type == 1 ? l10n.relatedBudgetLabel : l10n.relatedGoalLabel,
                value: _relatedName ?? l10n.notAttached,
                valueColor: _relatedName == null ? AppTheme.textSecondary : null,
                onTap: _pickRelated,
                trailing: _relatedId == null
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () => setState(() {
                              _relatedId = null;
                              _relatedName = null;
                            }),
                            child: Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                        ],
                      ),
              ),
            ],
          ]),
          const SizedBox(height: 16),
          _buildHint(l10n),
        ],
      ),
    );
  }

  Future<void> _showNoteEditor() async {
    final result = await showNoteEditor(context, initialText: _messageController.text);
    if (result != null) setState(() => _messageController.text = result);
  }

  /// Nói thẳng giới hạn hiện tại: app chưa đẩy thông báo, lời nhắc nằm ở danh sách.
  Widget _buildHint(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        kIsWeb ? l10n.reminderHintWeb : l10n.reminderHintText,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }

  Widget _buildTypeSelector(AppLocalizations l10n) {
    return FormCard(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          l10n.reminderTypeLabel,
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Wrap(
          spacing: 8,
          children: _typesOf(l10n).entries.map((entry) {
            final selected = _type == entry.key;
            return ChoiceChip(
              label: Text(entry.value),
              selected: selected,
              onSelected: (_) => setState(() {
                _type = entry.key;
                // Đổi loại thì bản ghi cũ không còn đúng bảng nữa, phải bỏ đi.
                _relatedId = null;
                _relatedName = null;
              }),
            );
          }).toList(),
        ),
      ),
    ]);
  }

  Widget _buildSaveBar(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.cardColor,
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _canSave ? _onSave : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : Text(
                    isEditing ? l10n.updateAction : l10n.createReminderAction,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _remindAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() => _remindAt = DateTime(
        picked.year, picked.month, picked.day, _remindAt.hour, _remindAt.minute));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_remindAt),
    );

    if (picked == null) return;

    setState(() => _remindAt = DateTime(_remindAt.year, _remindAt.month,
        _remindAt.day, picked.hour, picked.minute));
  }

  /// Nạp danh sách ngân sách/mục tiêu ngay lúc mở bảng chọn — không giữ cubit sống
  /// suốt màn hình chỉ để phục vụ một lần chọn.
  Future<void> _pickRelated() async {
    final options = await _loadRelatedOptions();
    if (!mounted) return;

    if (options.isEmpty) {
      AppLog.info(_type == 1
              ? 'Chưa có ngân sách nào để gắn.'
              : 'Chưa có mục tiêu nào để gắn.');
      return;
    }

    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: options
              .map((o) => ListTile(
                    title: Text(o.name),
                    trailing: o.id == _relatedId
                        ? Icon(Icons.check, color: AppTheme.primaryColor)
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _relatedId = o.id;
                        _relatedName = o.name;
                      });
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  Future<List<_RelatedOption>> _loadRelatedOptions() async {
    try {
      if (_type == 1) {
        final cubit = sl<BudgetCubit>();
        await cubit.loadBudgets();
        final state = cubit.state;
        await cubit.close();

        if (state is! BudgetLoaded) return [];
        // Kỳ dự kiến mang id của kỳ gốc — để lọt vào đây thì một ngân sách hiện nhiều lần.
        return state.budgets
            .where((b) => !b.isProjected)
            .map((b) => _RelatedOption(b.id, b.name))
            .toList();
      }

      final cubit = sl<WalletCubit>();
      await cubit.loadWallets();
      final state = cubit.state;
      await cubit.close();

      if (state is! WalletLoaded) return [];
      // Không có entity Goal riêng — một mục tiêu CHÍNH LÀ một ví tiết kiệm có đặt số
      // tiền cần đạt, xem Wallet.isGoal.
      return state.wallets.where((w) => w.isGoal).map((w) => _RelatedOption(w.id, w.name)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _onSave() async {
    final navigator = Navigator.of(context);

    setState(() => _saving = true);

    final title = _titleController.text.trim();
    final message = _messageController.text.trim().isEmpty
        ? null
        : _messageController.text.trim();

    try {
      if (isEditing) {
        // Loại nhắc nhở và bản ghi liên quan không sửa được sau khi tạo — hợp đồng
        // UpdateReminderRequest bên api/ không nhận hai trường đó.
        await _cubit.updateReminder(
          widget.reminder!.id,
          UpdateReminderRequest(
            title: title,
            message: message,
            remindAt: _remindAt.toUtc(),
          ),
        );
      } else {
        await _cubit.createReminder(CreateReminderRequest(
          title: title,
          message: message,
          reminderType: _type,
          relatedId: _needsRelated ? _relatedId : null,
          remindAt: _remindAt.toUtc(),
        ));
      }

      if (!mounted) return;
      AppLog.info(isEditing ? 'Đã cập nhật' : 'Đã tạo nhắc nhở');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppLog.error('Không lưu được: ${AppException.from(e).message}');
    }
  }

}
