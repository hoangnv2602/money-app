import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../budget/presentation/cubit/budget_cubit.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../domain/entities/reminder.dart';
import '../cubit/reminder_cubit.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/requests/create_reminder_request.dart';
import '../../domain/requests/update_reminder_request.dart';

/// Một lựa chọn trong danh sách bản ghi gắn kèm (ngân sách hoặc mục tiêu).
class _RelatedOption {
  final String id;
  final String name;

  const _RelatedOption(this.id, this.name);
}

/// Tạo/sửa lời nhắc.
class ReminderFormPage extends StatefulWidget {
  final Reminder? reminder;

  const ReminderFormPage({super.key, this.reminder});

  @override
  State<ReminderFormPage> createState() => _ReminderFormPageState();
}

class _ReminderFormPageState extends State<ReminderFormPage> {
  static const _types = <int, String>{
    2: 'Hoá đơn',
    1: 'Ngân sách',
    3: 'Mục tiêu',
    5: 'Tự đặt',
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
      _type = _types.containsKey(reminder.reminderType) ? reminder.reminderType : 5;
      _relatedId = reminder.relatedId;
      _relatedName = reminder.relatedName;
      _remindAt = reminder.remindAt;
    } else {
      // Mặc định nhắc 9h sáng mai — giờ tròn dễ đọc hơn là "đúng lúc này ngày mai".
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      _remindAt = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9);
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
    return BlocProvider<ReminderCubit>.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            isEditing ? 'Sửa nhắc nhở' : 'Nhắc nhở mới',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(child: _buildForm()),
            _buildSaveBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCard([
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nhắc việc gì',
                  hintText: 'Đóng tiền nhà',
                  border: InputBorder.none,
                ),
              ),
            ),
            const Divider(height: 1, indent: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _messageController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú',
                  hintText: 'Chuyển khoản cho chủ nhà trước ngày 5',
                  border: InputBorder.none,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _buildTypeSelector(),
          const SizedBox(height: 16),
          _buildCard([
            ListTile(
              leading: const Icon(Icons.event_outlined, color: AppTheme.textSecondary),
              title: const Text('Ngày nhắc'),
              subtitle: Text(DateFormat('EEEE, dd/MM/yyyy', 'vi').format(_remindAt)),
              trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              onTap: _pickDate,
            ),
            const Divider(height: 1, indent: 16),
            ListTile(
              leading: const Icon(Icons.schedule, color: AppTheme.textSecondary),
              title: const Text('Giờ nhắc'),
              subtitle: Text(DateFormat('HH:mm').format(_remindAt)),
              trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              onTap: _pickTime,
            ),
            if (_needsRelated) ...[
              const Divider(height: 1, indent: 16),
              ListTile(
                leading: const Icon(Icons.link, color: AppTheme.textSecondary),
                title: Text(_type == 1 ? 'Ngân sách liên quan' : 'Mục tiêu liên quan'),
                subtitle: Text(_relatedName ?? 'Không gắn'),
                trailing: _relatedId == null
                    ? const Icon(Icons.chevron_right, color: AppTheme.textSecondary)
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() {
                          _relatedId = null;
                          _relatedName = null;
                        }),
                      ),
                onTap: _pickRelated,
              ),
            ],
          ]),
          const SizedBox(height: 16),
          _buildHint(),
        ],
      ),
    );
  }

  /// Nói thẳng giới hạn hiện tại: app chưa đẩy thông báo, lời nhắc nằm ở danh sách.
  Widget _buildHint() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Lời nhắc hiện chỉ nằm trong danh sách "Nhắc nhở" — app chưa gửi thông báo '
        'ra ngoài, nên hãy mở app để xem việc đến hạn.',
        style: TextStyle(fontSize: 13),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return _buildCard([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          'Loại nhắc nhở',
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Wrap(
          spacing: 8,
          children: _types.entries.map((entry) {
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

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildSaveBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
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
                    isEditing ? 'Cập nhật' : 'Tạo nhắc nhở',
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
                        ? const Icon(Icons.check, color: AppTheme.primaryColor)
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
        return state.budgets.map((b) => _RelatedOption(b.id, b.name)).toList();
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
