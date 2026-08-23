import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../domain/entities/goal.dart';
import '../cubit/goal_cubit.dart';
import '../../../transaction/presentation/widgets/amount_field.dart';
import '../../../transaction/presentation/widgets/amount_keypad.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/note_editor_page.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/requests/create_goal_request.dart';
import '../../domain/requests/update_goal_request.dart';

/// Tạo/sửa mục tiêu tiết kiệm.
class GoalFormPage extends StatefulWidget {
  final Goal? goal;

  const GoalFormPage({super.key, this.goal});

  @override
  State<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends State<GoalFormPage> {
  late final GoalCubit _goalCubit;
  late final WalletCubit _walletCubit;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  /// Biểu thức đang gõ cho ô "Số tiền cần đạt" — xem [AmountKeypad.expression].
  String _amountExpression = '';
  bool _amountKeypadOpen = false;

  Wallet? _wallet;
  DateTime? _targetDate;
  bool _saving = false;

  bool get isEditing => widget.goal != null;

  @override
  void initState() {
    super.initState();
    _goalCubit = sl<GoalCubit>();
    _walletCubit = sl<WalletCubit>()..loadWallets();

    final goal = widget.goal;
    if (goal != null) {
      _nameController.text = goal.name;
      _amountExpression = goal.targetAmount.toStringAsFixed(0);
      _descriptionController.text = goal.description ?? '';
      _targetDate = goal.targetDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _goalCubit.close();
    _walletCubit.close();
    super.dispose();
  }

  double get _amount => AmountKeypad.evaluate(_amountExpression);

  bool get _canSave =>
      !_saving && _amount > 0 && _nameController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<GoalCubit>.value(value: _goalCubit),
        BlocProvider<WalletCubit>.value(value: _walletCubit),
      ],
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            isEditing ? 'Sửa mục tiêu' : 'Mục tiêu mới',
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
            _buildSaveBar(context),
            // Bàn phím số nằm dưới nút Lưu, giống bàn phím hệ thống trồi lên.
            if (_amountKeypadOpen)
              AmountKeypad(
                expression: _amountExpression,
                onChanged: (value) => setState(() => _amountExpression = value),
                onDone: () => setState(() {
                  final value = AmountKeypad.evaluate(_amountExpression);
                  _amountExpression = value == 0 ? '' : value.toStringAsFixed(0);
                  _amountKeypadOpen = false;
                }),
              ),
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
          FormCard(children: [
            FormLabeledTextField(
              icon: Icons.flag_outlined,
              label: 'Tên mục tiêu',
              controller: _nameController,
              hintText: 'VD: Mua xe máy',
              onChanged: (_) => setState(() {}),
            ),
          ]),
          const SizedBox(height: 16),
          FormCard(children: [
            AmountField(
              label: 'Số tiền cần đạt',
              expression: _amountExpression,
              currency: _wallet?.currency ?? 'VND',
              isOpen: _amountKeypadOpen,
              onTap: () => setState(() => _amountKeypadOpen = true),
              onClear: () => setState(() => _amountExpression = ''),
            ),
          ]),
          const SizedBox(height: 16),
          FormCard(children: [
            _buildWalletTile(),
            const FormDivider(),
            FormFieldRow(
              icon: Icons.event_outlined,
              label: 'Hạn hoàn thành',
              value: _targetDate == null
                  ? 'Không đặt hạn'
                  : DateFormat('dd/MM/yyyy').format(_targetDate!),
              valueColor: _targetDate == null ? AppTheme.textSecondary : null,
              onTap: _pickDate,
              trailing: _targetDate == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _targetDate = null),
                    ),
            ),
          ]),
          const SizedBox(height: 16),
          FormCard(children: [
            FormFieldRow(
              icon: Icons.notes_outlined,
              label: 'Ghi chú',
              value: _descriptionController.text.isEmpty
                  ? 'Chưa có ghi chú'
                  : _descriptionController.text,
              valueColor: _descriptionController.text.isEmpty ? AppTheme.textSecondary : null,
              onTap: _showNoteEditor,
              trailing: _descriptionController.text.isEmpty
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _descriptionController.clear()),
                          child: const Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                      ],
                    ),
            ),
          ]),
          const SizedBox(height: 16),
          _buildHint(),
        ],
      ),
    );
  }

  /// Giải thích cách tiến độ được tính, vì đây là điểm dễ hiểu nhầm nhất.
  Widget _buildHint() {
    final text = _wallet == null
        ? 'Chưa gắn ví: mục tiêu sẽ hiện 0% cho tới khi bạn chọn một ví để tích luỹ.'
        : 'Tiến độ tính theo số dư ví "${_wallet!.name}" — bỏ tiền vào ví là mục tiêu '
            'tự nhích lên, không cần cập nhật tay.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }

  Widget _buildWalletTile() {
    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) {
        final wallets = state is WalletLoaded ? state.wallets : <Wallet>[];

        // Sửa mục tiêu cũ: khớp lại ví đã gắn từ id server trả về.
        final goal = widget.goal;
        if (_wallet == null && goal?.walletId != null && wallets.isNotEmpty) {
          final matched = wallets.where((w) => w.id == goal!.walletId).firstOrNull;
          if (matched != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _wallet == null) setState(() => _wallet = matched);
            });
          }
        }

        return FormFieldRow(
          icon: Icons.savings_outlined,
          label: 'Ví tích luỹ',
          value: _wallet?.name ?? 'Chưa gắn ví',
          valueColor: _wallet == null ? AppTheme.textSecondary : null,
          onTap: () => _pickWallet(wallets),
        );
      },
    );
  }

  Widget _buildSaveBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _canSave ? () => _onSave(context) : null,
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
                    isEditing ? 'Cập nhật' : 'Tạo mục tiêu',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickWallet(List<Wallet> wallets) async {
    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);

    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: const Text('Không gắn ví'),
              subtitle: const Text('Theo dõi thủ công, tiến độ luôn 0%'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() => _wallet = null);
              },
            ),
            const Divider(height: 1),
            ...wallets.map((w) => ListTile(
                  title: Text(w.name),
                  subtitle: Text(
                    '${format.format(w.balance)} '
                    '${w.currency == 'VND' ? 'đ' : w.currency}',
                  ),
                  trailing: w.id == _wallet?.id
                      ? const Icon(Icons.check, color: AppTheme.primaryColor)
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _wallet = w);
                  },
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now().add(const Duration(days: 180)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _showNoteEditor() async {
    final result = await showNoteEditor(context, initialText: _descriptionController.text);
    if (result != null) setState(() => _descriptionController.text = result);
  }

  Future<void> _onSave(BuildContext context) async {
    final navigator = Navigator.of(context);

    setState(() => _saving = true);

    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim().isEmpty
        ? null
        : _descriptionController.text.trim();

    try {
      if (isEditing) {
        await _goalCubit.updateGoal(
          widget.goal!.id,
          UpdateGoalRequest(
            name: name,
            description: description,
            walletId: _wallet?.id,
            targetAmount: _amount,
            targetDate: _targetDate?.toUtc(),
          ),
        );
      } else {
        await _goalCubit.createGoal(CreateGoalRequest(
          name: name,
          description: description,
          walletId: _wallet?.id,
          targetAmount: _amount,
          targetDate: _targetDate?.toUtc(),
        ));
      }

      if (!mounted) return;
      AppLog.info(isEditing ? 'Đã cập nhật' : 'Đã tạo mục tiêu');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppLog.error('Không lưu được: ${AppException.from(e).message}');
    }
  }

}
