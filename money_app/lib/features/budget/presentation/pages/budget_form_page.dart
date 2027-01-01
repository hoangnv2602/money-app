import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../category/presentation/pages/category_picker_page.dart';
import '../../../../core/utils/category_icons.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/budget_period_calculator.dart';
import '../../domain/entities/budget_period_type.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/requests/create_budget_request.dart';
import '../../domain/requests/update_budget_request.dart';
import '../budget_label.dart';
import '../cubit/budget_cubit.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../transaction/presentation/widgets/amount_field.dart';
import '../../../transaction/presentation/widgets/amount_keypad.dart';
import '../../../../l10n/app_localizations.dart';

/// Tham số của màn form.
class BudgetFormArgs {
  /// Có giá trị = sửa ngân sách này; null = tạo mới.
  final Budget? budget;

  /// Tháng đang xem ở danh sách. Ngân sách mới (kỳ tháng, mặc định) thuộc về tháng đó
  /// chứ không phải tháng hiện tại — xem tháng sau rồi bấm thêm mà ngân sách rơi vào
  /// tháng này là sai.
  final int? month;
  final int? year;

  const BudgetFormArgs({this.budget, this.month, this.year});
}

enum _Scope { total, categories, remaining }

class BudgetFormPage extends StatefulWidget {
  final BudgetFormArgs args;

  const BudgetFormPage({super.key, this.args = const BudgetFormArgs()});

  @override
  State<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends State<BudgetFormPage> {
  late final BudgetCubit _budgetCubit;

  /// Biểu thức đang gõ cho ô "Số tiền" — xem [AmountKeypad.expression].
  String _amountExpression = '';

  /// Mở sẵn khi tạo mới vì nhập hạn mức luôn là việc đầu tiên người dùng làm — giống
  /// hành vi autofocus cũ của bàn phím hệ thống. Gán trong [initState] vì phụ thuộc
  /// [isEditing], mà [isEditing] lại đọc `widget` — chưa sẵn sàng lúc khởi tạo field.
  late bool _amountKeypadOpen;

  late _Scope _scope;
  List<Category> _selected = const [];
  bool _saving = false;

  /// Vì sao chưa lưu được, hiện ngay trên nút Lưu.
  String? _error;

  late BudgetPeriodType _periodType;

  /// Mốc để tính kỳ theo lịch (tuần/tháng/quý/năm) — xem [BudgetPeriodCalculator].
  /// Không dùng với kỳ tuỳ chỉnh.
  late DateTime _referenceDate;

  /// Chỉ dùng khi [_periodType] = custom.
  DateTime? _customStart;
  DateTime? _customEnd;

  bool _isRecurring = false;

  /// Danh mục lấy từ API. Trước đây là danh sách bịa với id '1'..'8' — gửi lên server
  /// sẽ hỏng vì id thật là Guid.
  List<Category> _categories = [];
  bool _loadingCategories = true;

  Budget? get _editing => widget.args.budget;
  bool get isEditing => _editing != null;

  @override
  void initState() {
    super.initState();
    _budgetCubit = sl<BudgetCubit>();
    _amountKeypadOpen = !isEditing;

    final editing = _editing;
    _scope = editing == null || editing.isOverall
        ? _Scope.total
        : editing.isRemaining
        ? _Scope.remaining
        : _Scope.categories;

    if (_editing != null) {
      _periodType = _editing!.periodType;
      _isRecurring = _editing!.isRecurring;
      _referenceDate = _editing!.startDate;
      _customStart = _editing!.startDate;
      _customEnd = _editing!.endDate;

      // Bỏ phần thập phân .0 cho số tròn: người dùng nhập "500000", không phải "500000.0".
      final amount = _editing!.amount;
      _amountExpression =
          amount == amount.roundToDouble() ? amount.toInt().toString() : amount.toString();
    } else {
      final now = MonthStart.of(DateTime.now());
      final month = widget.args.month ?? now.month;
      final year = widget.args.year ?? now.year;
      _periodType = BudgetPeriodType.month;
      _referenceDate = DateTime(year, month, MonthStart.day);
    }

    _loadCategories();
    _loadCurrency();
  }

  /// Ngân sách chỉ có nghĩa với danh mục chi tiêu, nên lọc bỏ thu nhập/vay nợ.
  Future<void> _loadCategories() async {
    try {
      final categories = (await sl<CategoryRepository>().getCategories()).mine;
      if (!mounted) return;

      setState(() {
        _categories = categories.where((c) => c.type == 2).toList();
        final ids = _editing?.categoryIds ?? const {};
        if (ids.isNotEmpty) {
          _selected = [
            for (final id in ids) ?_categories.where((c) => c.id == id).firstOrNull,
          ];
        }
        _loadingCategories = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCategories = false);
    }
  }

  double get _amount => AmountKeypad.evaluate(_amountExpression);

  bool get _canSave =>
      _amount > 0 && !_saving && (_periodType != BudgetPeriodType.custom || _customPeriodChosen);

  bool get _customPeriodChosen => _customStart != null && _customEnd != null;

  /// Kỳ đang chọn — dùng để xem trước, kiểm trùng và gửi lên server.
  (DateTime, DateTime)? get _period {
    if (_editing case final b?) return (b.startDate, b.endDate);

    if (_periodType == BudgetPeriodType.custom) {
      if (!_customPeriodChosen) return null;
      return BudgetPeriodCalculator.compute(
        _periodType,
        startDate: _customStart,
        endDate: _customEnd,
      );
    }

    return BudgetPeriodCalculator.compute(_periodType, referenceDate: _referenceDate);
  }

  String _scopeLabel(AppLocalizations l10n) {
    if (_editing case final b?) return budgetLabel(l10n, b, {for (final c in _categories) c.id: c});

    return switch (_scope) {
      _Scope.total => l10n.overallTotal,
      _Scope.remaining => l10n.remainingCategories,
      _Scope.categories => categoryNamesLabel(l10n, [for (final c in _selected) c.label]),
    };
  }

  String _periodTypeLabel(AppLocalizations l10n, BudgetPeriodType type) => switch (type) {
        BudgetPeriodType.week => l10n.periodTypeWeek,
        BudgetPeriodType.month => l10n.periodTypeMonth,
        BudgetPeriodType.quarter => l10n.periodTypeQuarter,
        BudgetPeriodType.year => l10n.periodTypeYear,
        BudgetPeriodType.custom => l10n.periodTypeCustom,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<BudgetCubit>.value(
      value: _budgetCubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppTheme.cardColor,
          elevation: 0,
          leading: IconButton(
            icon: Text(l10n.cancel,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            isEditing ? l10n.editBudget : l10n.addBudget,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FormCard(children: [
                      _buildCategoryField(l10n),
                      ?_buildScopeHint(l10n),
                      const FormDivider(),
                      _buildAmountField(l10n),
                      const FormDivider(),
                      _buildPeriodTypeField(l10n),
                      const FormDivider(),
                      if (_periodType == BudgetPeriodType.custom)
                        _buildCustomRangeFields(l10n)
                      else
                        _buildPeriodNavigator(l10n),
                      const FormDivider(),
                      _buildRecurringSwitch(l10n),
                    ]),
                    if (isEditing) ...[
                      const SizedBox(height: 8),
                      _LockedFieldsNote(l10n: l10n),
                    ],

                    if (_error case final message?)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                        child: Text(
                          message,
                          style: TextStyle(color: AppTheme.errorColor, height: 1.4),
                        ),
                      ),

                    const SizedBox(height: 16),
                    _ExplainerCard(l10n: l10n),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
            if (!_amountKeypadOpen || !AmountKeypad.coversSaveBar(context))
              _buildSaveButton(l10n),
            // Bàn phím số nằm dưới nút Lưu, giống bàn phím hệ thống trồi lên.
            if (_amountKeypadOpen)
              AmountKeypad(
                expression: _amountExpression,
                currency: _currency,
                onChanged: (value) => setState(() => _amountExpression = value),
                onDone: () => setState(() {
                  _amountExpression =
                      AmountKeypad.resolve(_amountExpression, currency: _currency);
                  _amountKeypadOpen = false;
                }),
              ),
          ],
        ),
      ),
    );
  }

  /// Đặt hạn mức cho "Ăn uống" rồi thấy "Ăn trưa" cũng trừ vào thì phải biết vì sao.
  Widget? _buildScopeHint(AppLocalizations l10n) {
    final ids = {for (final c in _selected) c.id};
    final children = [
      for (final c in _categories)
        if (ids.contains(c.parentCategoryId)) c.label,
    ];
    final text = _scope == _Scope.remaining
        ? l10n.budgetScopeRemainingHelp
        : children.isEmpty
        ? null
        : l10n.budgetIncludesChildren(children.join(', '));
    if (text == null) return null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(68, 0, 16, 12),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
    );
  }

  Widget _buildCategoryField(AppLocalizations l10n) {
    final first = _selected.firstOrNull;

    return Opacity(
      // Sửa thì không đổi được danh mục: UpdateBudgetRequest bên api/ chỉ nhận
      // name/amount/isActive/isRecurring.
      opacity: isEditing ? 0.6 : 1,
      child: FormFieldRow(
        icon: first != null ? categoryIcon(first.icon) : Icons.category_outlined,
        iconColor: first != null ? parseCategoryColor(first.color) : AppTheme.primaryColor,
        label: l10n.category,
        value: _scopeLabel(l10n),
        onTap: isEditing ? null : () => _pickScope(l10n),
      ),
    );
  }

  Widget _buildAmountField(AppLocalizations l10n) {
    return AmountField(
      label: l10n.amount,
      expression: _amountExpression,
      currency: _currency,
      isOpen: _amountKeypadOpen,
      onTap: () => setState(() => _amountKeypadOpen = true),
      onClear: () => setState(() => _amountExpression = ''),
    );
  }

  Widget _buildPeriodTypeField(AppLocalizations l10n) {
    return Opacity(
      opacity: isEditing ? 0.6 : 1,
      child: FormFieldRow(
        icon: Icons.event_repeat_outlined,
        label: l10n.periodTypeLabel,
        value: _periodTypeLabel(l10n, _periodType),
        onTap: isEditing ? null : () => _pickPeriodType(l10n),
      ),
    );
  }

  Future<void> _pickPeriodType(AppLocalizations l10n) async {
    final picked = await showModalBottomSheet<BudgetPeriodType>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(l10n.choosePeriodType,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            for (final type in BudgetPeriodType.values)
              ListTile(
                title: Text(_periodTypeLabel(l10n, type)),
                trailing: type == _periodType
                    ? Icon(Icons.check, color: AppTheme.primaryColor)
                    : null,
                onTap: () => Navigator.pop(ctx, type),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (picked != null && picked != _periodType) {
      setState(() {
        _periodType = picked;
        // Đổi loại kỳ thì bộ nhớ đệm ngày tuỳ chỉnh không còn hợp nghĩa nữa.
        if (picked != BudgetPeriodType.custom) {
          _customStart = null;
          _customEnd = null;
        }
      });
    }
  }

  Widget _buildPeriodNavigator(AppLocalizations l10n) {
    final (start, end) = _period!;

    return Opacity(
      opacity: isEditing ? 0.6 : 1,
      child: Row(
        children: [
          const SizedBox(width: 4),
          IconButton(
            icon: Icon(Icons.chevron_left, color: AppTheme.textSecondary),
            tooltip: l10n.previousMonth,
            onPressed: isEditing ? null : () => _shiftPeriod(-1),
          ),
          Expanded(
            child: Column(
              children: [
                Text(l10n.periodAppliedLabel,
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 2),
                Text(
                  '${AppDateFormat.date(start)} - ${AppDateFormat.date(end)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            tooltip: l10n.nextMonth,
            onPressed: isEditing ? null : () => _shiftPeriod(1),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  void _shiftPeriod(int delta) {
    setState(() {
      _referenceDate = BudgetPeriodCalculator.shiftReference(_periodType, _referenceDate, delta);
    });
  }

  Widget _buildCustomRangeFields(AppLocalizations l10n) {
    return Opacity(
      opacity: isEditing ? 0.6 : 1,
      child: Column(
        children: [
          FormFieldRow(
            icon: Icons.calendar_today_outlined,
            label: l10n.customStartDateLabel,
            value: _customStart == null ? '—' : AppDateFormat.date(_customStart!),
            onTap: isEditing ? null : () => _pickCustomDate(isStart: true),
          ),
          const FormDivider(),
          FormFieldRow(
            icon: Icons.calendar_today_outlined,
            label: l10n.customEndDateLabel,
            value: _customEnd == null ? '—' : AppDateFormat.date(_customEnd!),
            onTap: isEditing ? null : () => _pickCustomDate(isStart: false),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCustomDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showAppDatePicker(
      context: context,
      initialDate: (isStart ? _customStart : _customEnd) ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _customStart = picked;
        // Đổi ngày bắt đầu ra sau ngày kết thúc thì kéo luôn ngày kết thúc theo, tránh
        // gửi lên server một khoảng ngày ngược.
        if (_customEnd != null && _customEnd!.isBefore(picked)) _customEnd = picked;
      } else {
        _customEnd = picked;
        if (_customStart != null && _customStart!.isAfter(picked)) _customStart = picked;
      }
    });
  }

  Widget _buildRecurringSwitch(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.repeatBudgetLabel,
                    style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                Text(
                  l10n.repeatBudgetHelpText,
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          Switch(
            value: _isRecurring,
            onChanged: (v) => setState(() => _isRecurring = v),
            activeThumbColor: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _canSave ? _onSave : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppTheme.textSecondary.withValues(alpha: 0.1),
              disabledForegroundColor: AppTheme.textSecondary,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(
                    isEditing ? l10n.saveChanges : l10n.save,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickScope(AppLocalizations l10n) async {
    if (_loadingCategories) return;

    final picked = await showModalBottomSheet<_Scope>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(l10n.budgetScopeTitle,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            for (final (scope, title, help) in [
              (_Scope.total, l10n.overallTotal, l10n.budgetScopeTotalHelp),
              (_Scope.categories, l10n.chooseCategory, l10n.budgetScopeCategoriesHelp),
              (_Scope.remaining, l10n.remainingCategories, l10n.budgetScopeRemainingHelp),
            ])
              ListTile(
                title: Text(title),
                subtitle: Text(help, style: TextStyle(color: AppTheme.textSecondary)),
                trailing: scope == _scope
                    ? Icon(Icons.check, color: AppTheme.primaryColor)
                    : null,
                onTap: () => Navigator.pop(ctx, scope),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;

    if (picked == _Scope.categories) {
      await _pickCategories();
      return;
    }
    setState(() {
      _scope = picked;
      _selected = const [];
      _error = null;
    });
  }

  /// Ngân sách chỉ có nghĩa với danh mục chi tiêu ([_loadCategories] đã lọc sẵn), nên ẩn
  /// thanh tab.
  Future<void> _pickCategories() async {
    final picked = await Navigator.push<List<Category>>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: _categories,
          selectedMany: _selected,
          showTypeTabs: false,
        ),
      ),
    );
    if (picked == null || !mounted) return;

    setState(() {
      final known = {for (final c in _categories) c.id};
      _categories = [..._categories, ...picked.where((c) => !known.contains(c.id))];
      _scope = _Scope.categories;
      _selected = picked;
      _error = null;
    });
  }

  /// Hai ngân sách của cùng danh mục (và ví) không được chồng lấp kỳ lên nhau — API
  /// từ chối trùng bằng 400.
  ///
  /// Phải kiểm ở đây vì tạo ngân sách đi qua hàng đợi ngoại tuyến: repository ghi vào
  /// SQLite rồi trả về ngay, nên lỗi 400 của server rơi vào lượt đồng bộ sau và người
  /// dùng không bao giờ thấy. Không kiểm thì bản ghi cục bộ tồn tại mãi mà server không
  /// có, và người dùng tưởng đã tạo xong.
  Future<String?> _duplicateMessage(CreateBudgetRequest request) async {
    final l10n = AppLocalizations.of(context)!;
    final period = _period;
    if (period == null) return null;
    final (start, end) = period;

    final wanted = Budget(
      id: '',
      name: request.name,
      currency: _currency,
      amount: request.amount,
      spentAmount: 0,
      periodType: request.periodType,
      startDate: start,
      endDate: end,
      categoryId: request.categoryId,
      extraCategoryIds: request.extraCategoryIds,
      isRemaining: request.isRemaining,
      createdAt: start,
    );

    // Toàn bộ ngân sách chứ không lọc theo một mốc: kỳ tuần/quý/năm/tuỳ chỉnh có thể
    // trùng lấp với một kỳ tháng đã có mà không rơi đúng vào ngày 15 (mốc lọc trước đây).
    final clash = (await sl<BudgetRepository>().getBudgets())
        .where((b) => b.sharesScopeWith(wanted) && b.overlaps(start, end))
        .firstOrNull;
    if (clash == null) return null;

    return l10n.duplicateBudgetMessage(
      budgetLabel(l10n, clash, {for (final c in _categories) c.id: c}),
      '${AppDateFormat.date(clash.startDate)} - ${AppDateFormat.date(clash.endDate)}',
    );
  }

  late String _currency = _editing?.currency ?? FinanceService.defaultCurrency;

  /// Cùng cách chọn với server: ngân sách không gắn ví thì theo tiền của ví mặc định.
  Future<void> _loadCurrency() async {
    if (isEditing) return;
    final currency = await sl<FinanceService>().resolveCurrency(null);
    if (mounted) setState(() => _currency = currency);
  }

  Future<void> _onSave() async {
    final navigator = Navigator.of(context);
    // Không gửi walletId: ngân sách áp dụng cho mọi ví của người dùng.
    final request = CreateBudgetRequest(
      name: _scopeLabel(AppLocalizations.of(context)!),
      amount: _amount,
      currency: _currency,
      categoryId: _selected.firstOrNull?.id,
      extraCategoryIds: [for (final c in _selected.skip(1)) c.id],
      isRemaining: _scope == _Scope.remaining,
      periodType: _periodType,
      referenceDate: _periodType == BudgetPeriodType.custom ? null : _referenceDate,
      startDate: _customStart,
      endDate: _customEnd,
      isRecurring: _isRecurring,
    );
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      if (!isEditing) {
        final duplicate = await _duplicateMessage(request);
        if (duplicate != null) {
          if (!mounted) return;
          setState(() {
            _saving = false;
            _error = duplicate;
          });
          return;
        }
      }

      if (isEditing) {
        await _budgetCubit.updateBudget(
          _editing!.id,
          UpdateBudgetRequest(amount: _amount, isRecurring: _isRecurring),
        );
      } else {
        await _budgetCubit.createBudget(request);
      }

      if (!mounted) return;
      AppLog.info(isEditing ? 'Đã cập nhật ngân sách' : 'Đã tạo ngân sách');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;

      // Giữ nguyên form để sửa rồi thử lại — lỗi hay gặp nhất là đã có ngân sách chồng
      // kỳ cho cùng danh mục, và người dùng chỉ cần đổi kỳ là xong.
      setState(() {
        _saving = false;
        _error = AppException.from(e).message;
      });
    }
  }

}

class _LockedFieldsNote extends StatelessWidget {
  final AppLocalizations l10n;

  const _LockedFieldsNote({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        l10n.lockedFieldsNote,
        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
      ),
    );
  }
}

/// Ngân sách có vài luật dễ hiểu nhầm, nói rõ ngay trong form thay vì để người dùng đoán.
class _ExplainerCard extends StatelessWidget {
  final AppLocalizations l10n;

  const _ExplainerCard({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.budgetCalculationTitle,
            style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.budgetCalculationExplanation,
            style: TextStyle(color: AppTheme.textSecondary, height: 1.4, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
