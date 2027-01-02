import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/widgets/form_page.dart';
import '../../../../core/widgets/sheet_header.dart';
import '../../../../features/category/presentation/widgets/category_form_row.dart';
import '../../../wallet/domain/services/wallet_categories.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../category/presentation/pages/category_picker_page.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../../domain/repositories/recurring_transaction_repository.dart';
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
import '../../../../core/utils/category_icon_set.dart';

/// Tạo/sửa quy tắc sinh giao dịch định kỳ (tiền nhà, lương, phí thuê bao...).
///
/// Quy tắc phải đủ ví + danh mục + chu kỳ thì job nền mới sinh được giao dịch,
/// nên form bắt buộc chọn đủ trước khi cho lưu.
class RecurringTransactionFormPage extends StatefulWidget {
  final RecurringTransaction? recurringTransaction;

  /// Tạo hoá đơn thay vì giao dịch tự ghi. Đang sửa thì theo bản ghi.
  final bool isBill;

  RecurringTransactionFormPage({
    super.key,
    this.recurringTransaction,
    bool isBill = false,
  }) : isBill = isBill || (recurringTransaction?.isBill ?? false);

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
  String? _error;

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
      _amountExpression = AmountKeypad.plain(existing.amount);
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
      final categories = (await sl<CategoryRepository>().getCategories()).mine;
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

  double get _amount => AmountKeypad.evaluate(_amountExpression);

  bool get _canSave =>
      !_saving &&
      _amount > 0 &&
      _wallet != null &&
      _category != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return MultiBlocProvider(
      providers: [
        BlocProvider<RecurringTransactionCubit>.value(value: _recurringCubit),
        BlocProvider<WalletCubit>.value(value: _walletCubit),
      ],
      child: FormPage(
        title: switch ((widget.isBill, isEditing)) {
          (true, true) => l10n.billEdit,
          (true, false) => l10n.billAdd,
          (false, true) => l10n.editRecurringTransactionTitle,
          (false, false) => l10n.recurringTransactionTitle,
        },
        saving: _saving,
        error: _error,
        onSave: _canSave ? _onSave : null,
        delete: switch (widget.recurringTransaction) {
          final rule? => FormDelete(
              title: rule.isBill ? l10n.billDeleteTitle : l10n.deleteRuleTitle,
              message: rule.isBill
            ? l10n.billDeleteMessage(rule.description)
            : l10n.deleteRuleConfirmMessage(rule.description),
              run: () => sl<RecurringTransactionRepository>().deleteRecurringTransaction(rule.id),
              onError: (message) => setState(() => _error = message),
            ),
          null => null,
        },
        keypad: !_amountKeypadOpen
            ? null
            : AmountKeypad(
                expression: _amountExpression,
                currency: _wallet?.currency,
                onChanged: (value) => setState(() => _amountExpression = value),
                onDone: () => setState(() {
                  _amountExpression =
                      AmountKeypad.resolve(_amountExpression, currency: _wallet?.currency);
                  _amountKeypadOpen = false;
                }),
              ),
        children: [
          // API không cho đổi loại sau khi tạo.
          if (!isEditing && !widget.isBill)
            FormSegments<int>(
              options: [(2, l10n.tabExpense), (1, l10n.tabIncome), (3, l10n.tabDebt)],
              selected: _transactionType,
              onSelected: (type) => setState(() {
                _transactionType = type;
                // Danh mục cũ thuộc loại khác thì không còn hợp lệ.
                _category = null;
              }),
            ),
          FormCard(children: [
            AmountField(
              prominent: true,
              label: l10n.amount,
              expression: _amountExpression,
              currency: _wallet?.currency ?? FinanceService.defaultCurrency,
              isOpen: _amountKeypadOpen,
              onTap: () => setState(() => _amountKeypadOpen = true),
              onClear: () => setState(() => _amountExpression = ''),
            ),
            const FormDivider(),
            CategoryFormRow(
              category: _category,
              loading: _loadingCategories,
              onTap: _pickCategory,
            ),
            const FormDivider(),
            _buildWalletTile(l10n),
            const FormDivider(),
            FormTextField(
              icon: AppIcon.note,
              label: l10n.descriptionLabel,
              // Bỏ trống thì giao dịch mang tên danh mục, như khi ghi tay.
              hintText: _category?.label ?? l10n.categoryNameHint,
              controller: _descriptionController,
              onChanged: (_) => setState(() {}),
            ),
          ]),
          FormCard(children: [
            _buildFrequencyTile(l10n),
            if (_frequency.isMonthBased) ...[
              const FormDivider(),
              _buildDayOfMonthTile(l10n),
            ],
            // API không cho đổi ngày bắt đầu và ngày kết thúc sau khi tạo.
            if (!isEditing) ...[
              const FormDivider(),
              FormDateRow(
                label: widget.isBill ? l10n.billFirstDue : l10n.startFrom,
                date: _startDate,
                onTap: () => _pickDate(isStart: true),
                onChanged: (date) => setState(() => _startDate = date),
              ),
              const FormDivider(),
              FormFieldRow(
                icon: AppIcon.calendar,
                label: l10n.endLabel,
                value: _endDate == null ? l10n.noLimit : AppDateFormat.date(_endDate!),
                isEmpty: _endDate == null,
                onTap: () => _pickDate(isStart: false),
                onClear: () => setState(() => _endDate = null),
              ),
            ],
          ]),
          ?_buildSummary(l10n),
        ],
      ),
    );
  }

  /// Câu tóm tắt bằng lời để người dùng kiểm lại quy tắc trước khi lưu.
  Widget? _buildSummary(AppLocalizations l10n) {
    if (!_canSave) return null;

    final anchor = _frequency.isMonthBased
        ? l10n.recurringSummaryAnchor(_dayOfMonth ?? _startDate.day)
        : '';

    return FormNote(
      text: (widget.isBill ? l10n.billSummary : l10n.recurringSummary)(
        _frequency.label,
        anchor,
        AppMoneyFormat.currency(_amount, _wallet!.currency),
        _category!.label,
        _wallet!.name,
      ),
    );
  }

  Widget _buildWalletTile(AppLocalizations l10n) {
    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) {
        final wallets = state is WalletLoaded ? state.wallets : <Wallet>[];

        // Chọn sẵn ví mặc định: giao dịch sinh ra buộc phải rơi vào một ví cụ thể.
        if (_wallet == null && wallets.isNotEmpty) {
          final preferred = wallets.firstWhere(
            (w) => widget.recurringTransaction == null
                ? w.isDefault
                : w.id == widget.recurringTransaction!.walletId,
            orElse: () => wallets.first,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _wallet == null) setState(() => _wallet = preferred);
          });
        }

        return FormFieldRow(
          icon: AppIcon.wallet,
          leading: _wallet == null ? null : WalletIconTile(_wallet!),
          label: l10n.account,
          value: _wallet?.name ?? l10n.chooseAccount,
          isEmpty: _wallet == null,
          onTap: () => _pickWallet(wallets),
        );
      },
    );
  }

  Widget _buildFrequencyTile(AppLocalizations l10n) {
    return FormFieldRow(
      icon: AppIcon.recurring,
      label: l10n.repeatLabel,
      value: _frequency.label,
      onTap: _pickFrequency,
    );
  }

  Widget _buildDayOfMonthTile(AppLocalizations l10n) {
    return FormFieldRow(
      icon: AppIcon.recurring,
      label: l10n.dayOfMonthLabel,
      value: _dayOfMonth == null
          ? l10n.followStartDate(_startDate.day)
          : l10n.dayNumber(_dayOfMonth!),
      onTap: _pickDayOfMonth,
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
  /// Hiện đủ ba tab như màn Thêm giao dịch — mở sẵn đúng tab khớp với loại đã chọn ở
  /// chip trên, nhưng người dùng vẫn đổi tab ngay trong màn chọn được, không bị khoá
  /// vào một loại như trước.
  Future<void> _pickCategory() async {
    const tabByType = {2: 0, 1: 1, 3: 2};

    final picked = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: _categories.usableIn(_wallet, keep: _category?.id),
          selected: _category,
          initialTab: tabByType[_transactionType] ?? 0,
          showTypeTabs: !widget.isBill,
        ),
      ),
    );

    if (picked == null) return;

    // Người dùng có thể đổi tab (chi/thu/vay-nợ) ngay trong màn chọn danh mục rồi chọn
    // một danh mục khác loại — chip loại giao dịch ở ngoài phải đổi theo, không thì chip
    // và danh mục đang hiện trên form lệch loại với nhau. Giống add_transaction_page,
    // tab "Vay/Nợ" gộp cả hai chiều API (3 = đi vay/thu nợ, 6 = trả nợ/cho vay) nên chip
    // (chỉ có giá trị 3) không phân biệt được chiều — `_onSave` đọc thẳng
    // `_category!.type` để không mất thông tin này, xem thêm ở đó.
    final chipValue = switch (picked.type) {
      1 => 1, // thu nhập
      3 || 6 => 3, // vay/nợ
      _ => 2, // chi tiêu
    };

    setState(() {
      if (!_categories.any((c) => c.id == picked.id)) _categories = [..._categories, picked];
      _category = picked;
      _transactionType = chipValue;
    });
  }

  Future<void> _pickFrequency() async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            SheetHeader(AppLocalizations.of(ctx)!.repeatLabel),
            ...RecurringFrequency.values.map((f) => ListTile(
                    title: Text(f.label),
                    trailing: f == _frequency
                        ? Icon(Icons.check, color: AppTheme.primaryColor)
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _frequency = f;
                        if (!f.isMonthBased) _dayOfMonth = null;
                      });
                    },
                  )),
          ],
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

  Future<void> _onSave() async {
    final navigator = Navigator.of(context);

    setState(() {
      _saving = true;
      _error = null;
    });

    final typed = _descriptionController.text.trim();
    final description = typed.isEmpty ? _category!.label : typed;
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
        // Lấy thẳng từ danh mục đã chọn, không suy từ chip: chip "Vay/Nợ" chỉ có một
        // giá trị (3) trong khi màn chọn danh mục cho chọn cả hai chiều API (3 = đi
        // vay/thu nợ, 6 = trả nợ/cho vay) — suy từ chip sẽ luôn gửi sai chiều 6 thành 3,
        // sai dấu cộng/trừ số dư ví lúc job nền sinh giao dịch. Giống hệt cách
        // add_transaction_page đọc `_selectedCategory!.type`.
        await _recurringCubit
            .createRecurringTransaction(CreateRecurringTransactionRequest(
          walletId: _wallet!.id,
          categoryId: _category!.id,
          description: description,
          amount: _amount,
          transactionType: _category!.type,
          frequency: _frequency.value,
          dayOfMonth: dayOfMonth,
          startDate: _startDate.toUtc(),
          endDate: _endDate?.toUtc(),
          isBill: widget.isBill,
        ));
      }

      if (!mounted) return;
      AppLog.info(isEditing ? 'Đã cập nhật' : 'Đã tạo quy tắc định kỳ');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      final message = AppException.from(e).message;
      setState(() {
        _saving = false;
        _error = message;
      });
      AppLog.error('Không lưu được: $message');
    }
  }

}
