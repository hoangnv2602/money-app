import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../category/presentation/pages/category_picker_page.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../cubit/recurring_transaction_cubit.dart';
import '../../../transaction/presentation/widgets/amount_field.dart';
import '../../../transaction/presentation/widgets/amount_keypad.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/requests/create_recurring_transaction_request.dart';
import '../../domain/requests/update_recurring_transaction_request.dart';
import '../../../../l10n/app_localizations.dart';

/// Tạo/sửa quy tắc sinh giao dịch định kỳ (tiền nhà, lương, phí thuê bao...).
///
/// Quy tắc phải đủ ví + danh mục + chu kỳ thì job nền mới sinh được giao dịch,
/// nên form bắt buộc chọn đủ trước khi cho lưu.
class RecurringTransactionFormPage extends StatefulWidget {
  final RecurringTransaction? recurringTransaction;

  const RecurringTransactionFormPage({super.key, this.recurringTransaction});

  @override
  State<RecurringTransactionFormPage> createState() => _RecurringFormPageState();
}

class _RecurringFormPageState extends State<RecurringTransactionFormPage> {
  late final RecurringTransactionCubit _recurringCubit;
  late final WalletCubit _walletCubit;

  final _descriptionController = TextEditingController();

  /// Biểu thức đang gõ cho ô "Số tiền" — xem [AmountKeypad.expression].
  String _amountExpression = '';
  bool _amountKeypadOpen = false;

  /// 1 = thu nhập, 2 = chi tiêu, 3 = vay/nợ — khớp TransactionType của API.
  int _transactionType = 2;

  Wallet? _wallet;
  Category? _category;
  RecurringFrequency _frequency = RecurringFrequency.monthly;
  int? _dayOfMonth;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  List<Category> _categories = [];
  bool _loadingCategories = true;
  bool _saving = false;

  bool get isEditing => widget.recurringTransaction != null;

  @override
  void initState() {
    super.initState();
    _recurringCubit = sl<RecurringTransactionCubit>();
    _walletCubit = sl<WalletCubit>()..loadWallets();
    _loadCategories();

    final existing = widget.recurringTransaction;
    if (existing != null) {
      _descriptionController.text = existing.description;
      _amountExpression = existing.amount.toStringAsFixed(0);
      _transactionType = existing.transactionType;
      _frequency = existing.frequency;
      _dayOfMonth = existing.dayOfMonth;
      _startDate = existing.nextOccurrence;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _recurringCubit.close();
    _walletCubit.close();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (!mounted) return;

      setState(() {
        _categories = categories;
        _loadingCategories = false;

        // Sửa quy tắc cũ: khớp lại danh mục đã chọn từ id server trả về.
        final existing = widget.recurringTransaction;
        if (existing != null) {
          _category =
              categories.where((c) => c.id == existing.categoryId).firstOrNull;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCategories = false);
    }
  }

  List<Category> get _currentCategories =>
      _categories.where((c) => c.type == _transactionType).toList();

  double get _amount => AmountKeypad.evaluate(_amountExpression);

  bool get _canSave =>
      !_saving &&
      _amount > 0 &&
      _wallet != null &&
      _category != null &&
      _descriptionController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return MultiBlocProvider(
      providers: [
        BlocProvider<RecurringTransactionCubit>.value(value: _recurringCubit),
        BlocProvider<WalletCubit>.value(value: _walletCubit),
      ],
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            isEditing ? l10n.editRecurringTransactionTitle : l10n.recurringTransactionTitle,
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
            Expanded(child: _buildForm(l10n)),
            _buildSaveBar(context, l10n),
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

  Widget _buildForm(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTypeSelector(l10n),
          const SizedBox(height: 16),
          FormCard(children: [
            AmountField(
              label: l10n.amount,
              expression: _amountExpression,
              currency: _wallet?.currency ?? 'VND',
              isOpen: _amountKeypadOpen,
              onTap: () => setState(() => _amountKeypadOpen = true),
              onClear: () => setState(() => _amountExpression = ''),
            ),
            const FormDivider(),
            FormTextField(
              icon: Icons.short_text,
              controller: _descriptionController,
              hintText: l10n.descriptionHint,
              onChanged: (_) => setState(() {}),
            ),
          ]),
          const SizedBox(height: 16),
          FormCard(children: [
            _buildWalletTile(l10n),
            const FormDivider(),
            _buildCategoryTile(l10n),
          ]),
          const SizedBox(height: 16),
          FormCard(children: [
            _buildFrequencyTile(l10n),
            if (_frequency.isMonthBased) ...[
              const FormDivider(),
              _buildDayOfMonthTile(l10n),
            ],
            const FormDivider(),
            FormFieldRow(
              icon: Icons.calendar_today_outlined,
              label: l10n.startFrom,
              value: DateFormat('dd/MM/yyyy').format(_startDate),
              onTap: () => _pickDate(isStart: true),
            ),
            const FormDivider(),
            FormFieldRow(
              icon: Icons.event_busy_outlined,
              label: l10n.endLabel,
              value: _endDate == null
                  ? l10n.noLimit
                  : DateFormat('dd/MM/yyyy').format(_endDate!),
              valueColor: _endDate == null ? AppTheme.textSecondary : null,
              onTap: () => _pickDate(isStart: false),
              trailing: _endDate == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _endDate = null),
                    ),
            ),
          ]),
          const SizedBox(height: 16),
          _buildSummary(l10n),
        ],
      ),
    );
  }

  /// Câu tóm tắt bằng lời để người dùng kiểm lại quy tắc trước khi lưu.
  Widget _buildSummary(AppLocalizations l10n) {
    if (!_canSave) return const SizedBox.shrink();

    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);
    final anchor = _frequency.isMonthBased
        ? l10n.recurringSummaryAnchor(_dayOfMonth ?? _startDate.day)
        : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        l10n.recurringSummary(
            _frequency.label, anchor, format.format(_amount), _category!.name, _wallet!.name),
        style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
      ),
    );
  }

  Widget _buildTypeSelector(AppLocalizations l10n) {
    final types = [
      (2, l10n.typeExpense),
      (1, l10n.typeIncome),
      (3, l10n.typeDebt),
    ];

    return FormCard(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          l10n.transactionTypeLabel,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Wrap(
          spacing: 8,
          children: [
            for (final (value, label) in types)
              ChoiceChip(
                label: Text(label),
                selected: _transactionType == value,
                onSelected: (_) => setState(() {
                  _transactionType = value;
                  // Danh mục cũ thuộc loại khác thì không còn hợp lệ.
                  _category = null;
                }),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildWalletTile(AppLocalizations l10n) {
    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) {
        final wallets = state is WalletLoaded ? state.wallets : <Wallet>[];

        // Chọn sẵn ví mặc định: giao dịch sinh ra buộc phải rơi vào một ví cụ thể.
        if (_wallet == null && wallets.isNotEmpty) {
          final preferred = wallets.firstWhere(
            (w) => w.isDefault,
            orElse: () => wallets.first,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _wallet == null) setState(() => _wallet = preferred);
          });
        }

        return FormFieldRow(
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.walletLabel,
          value: _wallet?.name ?? l10n.chooseWallet,
          valueColor: _wallet == null ? AppTheme.textSecondary : null,
          onTap: () => _pickWallet(wallets),
        );
      },
    );
  }

  Widget _buildCategoryTile(AppLocalizations l10n) {
    return FormFieldRow(
      icon: Icons.category_outlined,
      label: l10n.category,
      value: _category?.name ?? (_loadingCategories ? l10n.loadingEllipsis : l10n.chooseCategory),
      valueColor: _category == null ? AppTheme.textSecondary : null,
      onTap: _loadingCategories ? null : _pickCategory,
    );
  }

  Widget _buildFrequencyTile(AppLocalizations l10n) {
    return FormFieldRow(
      icon: Icons.repeat,
      label: l10n.repeatLabel,
      value: _frequency.label,
      onTap: _pickFrequency,
    );
  }

  Widget _buildDayOfMonthTile(AppLocalizations l10n) {
    return FormFieldRow(
      icon: Icons.event_repeat,
      label: l10n.dayOfMonthLabel,
      value: _dayOfMonth == null
          ? l10n.followStartDate(_startDate.day)
          : l10n.dayNumber(_dayOfMonth!),
      onTap: _pickDayOfMonth,
    );
  }

  Widget _buildSaveBar(BuildContext context, AppLocalizations l10n) {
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
                    isEditing ? l10n.updateAction : l10n.createRuleAction,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickWallet(List<Wallet> wallets) async {
    final picked = await showWalletPicker(context: context, wallets: wallets, selected: _wallet);
    if (picked != null) setState(() => _wallet = picked);
  }

  /// Dùng chung đúng một màn chọn danh mục với form thêm giao dịch — trước đây mỗi form
  /// tự vẽ một bảng chọn khác nhau (có nơi phẳng, có nơi phân nhóm), tên gọi cũng lệch
  /// nhau ("Chọn nhóm" so với "Chọn danh mục") dù cùng là chọn một danh mục.
  ///
  /// Loại giao dịch đã chọn sẵn bằng chip riêng ở trên nên ẩn thanh tab của màn chọn,
  /// tránh để người dùng chọn nhầm danh mục khác loại.
  Future<void> _pickCategory() async {
    // CategoryPickerPage tự lọc lại theo tab ngay cả khi đã ẩn thanh tab, nên phải trỏ
    // đúng tab khớp với loại đã chọn — lệch tab là danh sách hiện ra trống trơn dù
    // [_currentCategories] không hề rỗng.
    const tabByType = {2: 0, 1: 1, 3: 2};

    final picked = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: _currentCategories,
          selected: _category,
          initialTab: tabByType[_transactionType] ?? 0,
          showTypeTabs: false,
        ),
      ),
    );

    if (picked != null) setState(() => _category = picked);
  }

  Future<void> _pickFrequency() async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: RecurringFrequency.values
              .map((f) => ListTile(
                    title: Text(f.label),
                    trailing: f == _frequency
                        ? const Icon(Icons.check, color: AppTheme.primaryColor)
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _frequency = f;
                        if (!f.isMonthBased) _dayOfMonth = null;
                      });
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  Future<void> _pickDayOfMonth() async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: GridView.count(
          shrinkWrap: true,
          crossAxisCount: 7,
          padding: const EdgeInsets.all(12),
          children: [
            for (var day = 1; day <= 31; day++)
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _dayOfMonth = day);
                },
                child: Center(
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontWeight:
                          _dayOfMonth == day ? FontWeight.bold : FontWeight.normal,
                      color: _dayOfMonth == day
                          ? AppTheme.primaryColor
                          : AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: isStart ? _startDate : (_endDate ?? _startDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _onSave(BuildContext context) async {
    final navigator = Navigator.of(context);

    setState(() => _saving = true);

    final description = _descriptionController.text.trim();
    final dayOfMonth =
        _frequency.isMonthBased ? (_dayOfMonth ?? _startDate.day) : null;

    try {
      if (isEditing) {
        // API chỉ cho sửa các trường này; đổi ví/danh mục thì xoá rồi tạo lại.
        await _recurringCubit.updateRecurringTransaction(
          widget.recurringTransaction!.id,
          UpdateRecurringTransactionRequest(
            description: description,
            amount: _amount,
            frequency: _frequency.value,
            dayOfMonth: dayOfMonth,
          ),
        );
      } else {
        await _recurringCubit
            .createRecurringTransaction(CreateRecurringTransactionRequest(
          walletId: _wallet!.id,
          categoryId: _category!.id,
          description: description,
          amount: _amount,
          transactionType: _transactionType,
          frequency: _frequency.value,
          dayOfMonth: dayOfMonth,
          startDate: _startDate.toUtc(),
          endDate: _endDate?.toUtc(),
        ));
      }

      if (!mounted) return;
      AppLog.info(isEditing ? 'Đã cập nhật' : 'Đã tạo quy tắc định kỳ');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppLog.error('Không lưu được: ${AppException.from(e).message}');
    }
  }

}
