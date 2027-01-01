import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/filter_chip_bar.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../category/presentation/pages/category_picker_page.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../domain/entities/transaction_search_filter.dart';
import '../../domain/entities/transaction_type_filter.dart';
import '../widgets/amount_field.dart';
import '../widgets/amount_keypad.dart';
import 'transaction_search_result_page.dart';

/// Tìm trong toàn bộ lịch sử theo nhiều điều kiện. Ô tìm ở sổ giao dịch thì chỉ lọc kỳ đang xem.
class TransactionSearchPage extends StatefulWidget {
  /// Mọi ví, kể cả ví đã lưu trữ: giao dịch cũ của chúng vẫn nằm trong sổ.
  final List<Wallet> wallets;
  final Wallet? initialWallet;
  final String initialKeyword;

  const TransactionSearchPage({
    super.key,
    required this.wallets,
    this.initialWallet,
    this.initialKeyword = '',
  });

  @override
  State<TransactionSearchPage> createState() => _TransactionSearchPageState();
}

enum _AmountSide { from, to }

class _TransactionSearchPageState extends State<TransactionSearchPage> {
  late final _keyword = TextEditingController(text: widget.initialKeyword);
  late Wallet? _wallet = widget.initialWallet;
  Category? _category;
  List<Category> _categories = const [];
  TransactionTypeFilter _type = TransactionTypeFilter.all;
  String _min = '';
  String _max = '';
  _AmountSide? _keypad;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _keyword.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (mounted) setState(() => _categories = categories);
    } catch (e) {
      AppLog.error('Không đọc được danh mục', e);
    }
  }

  static double? _amountOf(String expression) =>
      expression.isEmpty ? null : AmountKeypad.evaluate(expression);

  bool get _amountsInvalid {
    final (min, max) = (_amountOf(_min), _amountOf(_max));
    return min != null && max != null && min > max;
  }

  void _reset() => setState(() {
        _keyword.clear();
        _wallet = null;
        _category = null;
        _type = TransactionTypeFilter.all;
        _min = _max = '';
        _keypad = null;
        _from = _to = null;
      });

  void _search() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _keypad = null);

    final category = _category;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TransactionSearchResultPage(
          filter: TransactionSearchFilter(
            keyword: _keyword.text,
            wallet: _wallet,
            categoryIds: category == null
                ? null
                : {
                    category.id,
                    for (final child in _categories)
                      if (child.parentCategoryId == category.id) child.id,
                  },
            type: _type,
            minAmount: _amountOf(_min),
            maxAmount: _amountOf(_max),
            from: _from,
            to: _to,
          ),
        ),
      ),
    );
  }

  Future<void> _pickWallet() async {
    final picked = await showWalletPicker(
      context: context,
      wallets: widget.wallets,
      selected: _wallet,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _wallet = picked;
      _category = _pickableCategories.where((c) => c.id == _category?.id).firstOrNull;
    });
  }

  List<Category> get _pickableCategories => switch (_wallet) {
        final wallet? when wallet.isShared => _categories.ofWalletOwner(wallet.customerId),
        _ => _categories.mine,
      };

  Future<void> _pickCategory() async {
    final picked = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: _pickableCategories,
          selected: _category,
          allowCreate: false,
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _category = picked);
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showAppDatePicker(
      context: context,
      initialDate: (isFrom ? _from : _to) ?? _from ?? _to ?? DateTime.now(),
      // Chặn khoảng ngược ngay ở lịch, khỏi phải báo lỗi sau.
      firstDate: isFrom ? DateTime(2000) : _from ?? DateTime(2000),
      lastDate: isFrom ? _to ?? DateTime(2100) : DateTime(2100),
      title: isFrom ? l10n.fromDate : l10n.toDate,
    );
    if (picked == null || !mounted) return;
    setState(() => isFrom ? _from = DateUtils.dateOnly(picked) : _to = DateUtils.dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final keypad = _keypad;
    final currency = _wallet?.currency ?? FinanceService.defaultCurrency;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.advancedSearch,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        actions: [TextButton(onPressed: _reset, child: Text(l10n.searchResetFilters))],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  FormCard(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: TextField(
                          controller: _keyword,
                          onTap: () => setState(() => _keypad = null),
                          onSubmitted: (_) => _amountsInvalid ? null : _search(),
                          textInputAction: TextInputAction.search,
                          style: TextStyle(fontSize: 15, color: AppTheme.textPrimary),
                          decoration: InputDecoration(
                            hintText: l10n.searchByNameNoteCategoryHint,
                            hintStyle: TextStyle(fontSize: 15, color: AppTheme.textSecondary),
                            icon: const LeadingIconChip(icon: Icons.search),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilterChipBar<TransactionTypeFilter>(
                    selected: _type,
                    onSelected: (type) => setState(() => _type = type),
                    options: [
                      (TransactionTypeFilter.all, l10n.filterAll),
                      (TransactionTypeFilter.expense, l10n.filterExpense),
                      (TransactionTypeFilter.income, l10n.filterIncome),
                      (TransactionTypeFilter.debt, l10n.filterDebt),
                      (TransactionTypeFilter.transfer, l10n.filterTransfer),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FormCard(
                    children: [
                      _buildChoice(
                        icon: Icons.account_balance_wallet_outlined,
                        label: l10n.walletLabel,
                        value: _wallet?.name,
                        empty: l10n.allWallets,
                        onTap: _pickWallet,
                        onClear: () => _wallet = null,
                      ),
                      const FormDivider(),
                      _buildChoice(
                        icon: Icons.category_outlined,
                        label: l10n.category,
                        value: _category?.label,
                        empty: l10n.allCategoriesOption,
                        onTap: _pickCategory,
                        onClear: () => _category = null,
                      ),
                      const FormDivider(),
                      _buildChoice(
                        icon: Icons.calendar_today_outlined,
                        label: l10n.fromDate,
                        value: _from == null ? null : AppDateFormat.date(_from!),
                        empty: l10n.anyDate,
                        onTap: () => _pickDate(isFrom: true),
                        onClear: () => _from = null,
                      ),
                      const FormDivider(),
                      _buildChoice(
                        icon: Icons.event_outlined,
                        label: l10n.toDate,
                        value: _to == null ? null : AppDateFormat.date(_to!),
                        empty: l10n.anyDate,
                        onTap: () => _pickDate(isFrom: false),
                        onClear: () => _to = null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FormCard(
                    children: [
                      _buildAmount(_AmountSide.from, l10n.amountFrom, _min, currency),
                      const FormDivider(),
                      _buildAmount(_AmountSide.to, l10n.amountTo, _max, currency),
                    ],
                  ),
                  if (_amountsInvalid) FormErrorBox(l10n.amountRangeInvalid),
                ],
              ),
            ),
            if (keypad == null || !AmountKeypad.coversSaveBar(context))
              FormSaveBar(label: l10n.search, onPressed: _amountsInvalid ? null : _search),
            if (keypad != null)
              AmountKeypad(
                expression: keypad == _AmountSide.from ? _min : _max,
                currency: currency,
                onChanged: (value) => setState(() => _setAmount(keypad, value)),
                onDone: () => setState(() {
                  _setAmount(
                    keypad,
                    AmountKeypad.resolve(
                      keypad == _AmountSide.from ? _min : _max,
                      currency: currency,
                    ),
                  );
                  _keypad = null;
                }),
              ),
          ],
        ),
      ),
    );
  }

  void _setAmount(_AmountSide side, String value) =>
      side == _AmountSide.from ? _min = value : _max = value;

  Widget _buildAmount(_AmountSide side, String label, String expression, String currency) =>
      AmountField(
        label: label,
        expression: expression,
        currency: currency,
        isOpen: _keypad == side,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => _keypad = side);
        },
        onClear: () => setState(() => _setAmount(side, '')),
      );

  Widget _buildChoice({
    required IconData icon,
    required String label,
    required String? value,
    required String empty,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) =>
      FormFieldRow(
        icon: icon,
        label: label,
        value: value ?? empty,
        valueColor: value == null ? AppTheme.textSecondary : null,
        onTap: () {
          setState(() => _keypad = null);
          onTap();
        },
        trailing: value == null
            ? null
            : IconButton(
                icon: Icon(Icons.close, color: AppTheme.textSecondary),
                tooltip: AppLocalizations.of(context)!.clearFilter,
                onPressed: () => setState(onClear),
              ),
      );
}
