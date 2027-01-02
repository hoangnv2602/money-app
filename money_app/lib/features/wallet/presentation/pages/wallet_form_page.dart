import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/form_page.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/sheet_header.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/requests/create_wallet_request.dart';
import '../../domain/requests/update_wallet_request.dart';
import '../../domain/wallet_quota.dart';
import '../widgets/day_of_month_picker.dart';
import '../cubit/wallet_cubit.dart';
import '../../../transaction/presentation/widgets/amount_field.dart';
import '../../../transaction/presentation/widgets/amount_keypad.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../currency/domain/entities/currency.dart';
import '../../../currency/domain/repositories/currency_repository.dart';
import '../../../../core/locale/system_names.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../category/presentation/widgets/category_icon_picker.dart';

class WalletFormPage extends StatelessWidget {
  final WalletType walletType;
  final Wallet? wallet;

  /// True khi màn này được mở thẳng một sheet (sửa ví, hoặc tạo mục tiêu tiết kiệm mới
  /// từ danh sách mục tiêu) — đóng lại chỉ cần một lần `pop`. False khi mở qua luồng
  /// chọn loại ví (`AddWalletPage`, sheet chồng lên sheet), lúc đó phải đóng cả hai
  /// sheet (màn chọn loại lẫn form này).
  final bool standalone;

  const WalletFormPage({super.key, required this.walletType, this.standalone = false}) : wallet = null;

  /// Sửa ví có sẵn — loại ví và đơn vị tiền tệ giữ nguyên từ lúc tạo, không cho đổi ở
  /// đây: đổi loại/tiền tệ sau khi đã có giao dịch sẽ làm số dư và lịch sử sai lệch.
  WalletFormPage.edit(Wallet wallet, {super.key})
      : wallet = wallet,
        walletType = WalletTypeExtension.fromValue(wallet.walletType),
        standalone = true;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WalletCubit>(),
      child: _WalletFormPageContent(walletType: walletType, wallet: wallet, standalone: standalone),
    );
  }
}

class _WalletFormPageContent extends StatefulWidget {
  final WalletType walletType;
  final Wallet? wallet;
  final bool standalone;

  const _WalletFormPageContent({required this.walletType, this.wallet, required this.standalone});

  @override
  State<_WalletFormPageContent> createState() => _WalletFormPageContentState();
}

class _WalletFormPageContentState extends State<_WalletFormPageContent> {
  final _nameController = TextEditingController();
  final _bankController = TextEditingController();
  final _noteController = TextEditingController();

  /// Biểu thức đang gõ cho từng ô tiền ('balance', 'goal', 'limit') — xem
  /// [AmountKeypad.expression].
  final _expressions = {'balance': '', 'goal': '', 'limit': ''};

  /// Ô tiền nào đang mở bàn phím, null nếu chưa mở ô nào.
  /// Chỉ một bàn phím hiện tại một thời điểm, giống một bàn phím hệ thống chuyển ô.
  String? _openAmountField;

  String _selectedCurrency = FinanceService.defaultCurrency;
  bool _excludeFromTotal = false;

  /// Null = chưa chọn, hình đi theo tên và loại ví.
  String? _icon;

  /// Null = không đặt hạn — khớp đúng cách mục tiêu tiết kiệm dùng trước đây.
  DateTime? _endDate;

  int? _statementDay;
  int? _paymentDueDay;

  bool _saving = false;
  String? _error;

  int? _reachedLimit;
  WalletType get _type => widget.walletType;
  bool get _isEditing => widget.wallet != null;
  bool get _isCredit => _type == WalletType.credit;

  @override
  void initState() {
    super.initState();
    if (!_isEditing) _checkLimit();
    final wallet = widget.wallet;
    if (wallet != null) {
      _nameController.text = wallet.name;
      _bankController.text = wallet.bankName ?? '';
      _noteController.text = wallet.note ?? '';
      _selectedCurrency = wallet.currency;
      _excludeFromTotal = wallet.excludeFromTotal;
      _icon = wallet.icon;
      // Thẻ tín dụng lưu số nợ thành số dư âm, còn trên form người dùng gõ số nợ.
      final initial = _isCredit ? -wallet.initialBalance : wallet.initialBalance;
      _expressions['balance'] = initial == 0 ? '' : AmountKeypad.plain(initial);
      for (final (field, value) in [
        ('goal', wallet.targetAmount),
        ('limit', wallet.creditLimit),
      ]) {
        if (value != null && value != 0) _expressions[field] = AmountKeypad.plain(value);
      }
      _statementDay = wallet.statementDay;
      _paymentDueDay = wallet.paymentDueDay;
      _endDate = wallet.targetDate;
    }
  }

  static const _banks = [
    'Vietcombank',
    'BIDV',
    'VietinBank',
    'ACB',
    'MB Bank',
    'TPBank',
    'Sacombank',
    'Shinhan Bank',
    'VPBank',
    'OCB',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _bankController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Màn mục tiêu mở thẳng form này, không qua màn chọn loại ví.
  Future<void> _checkLimit() async {
    await for (final limit in watchWalletLimit()) {
      if (!mounted) return;
      setState(() => _reachedLimit = limit);
    }
  }

  bool get _canSave =>
      !_saving &&
      _reachedLimit == null &&
      _nameController.text.isNotEmpty &&
      (!_isCredit || _amountOf('limit') > 0);

  double _amountOf(String field) => AmountKeypad.evaluate(_expressions[field]!);

  String _typeDisplayName(AppLocalizations l10n, WalletType type) => switch (type) {
        WalletType.cash => l10n.walletTypeCash,
        WalletType.bank => l10n.walletTypeBank,
        WalletType.eWallet => l10n.walletTypeEWallet,
        WalletType.savings => l10n.walletTypeSavings,
        WalletType.credit => l10n.walletTypeCredit,
      };

  Future<void> _pickIcon(String current) async {
    FocusScope.of(context).unfocus();
    final picked = await showCategoryIconPicker(context, selected: current, forWallet: true);
    if (picked != null && mounted) setState(() => _icon = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final limit = _reachedLimit;
    final (icon, color) = walletLook(
      name: _nameController.text,
      walletType: _type.apiValue,
      icon: _icon,
      color: widget.wallet?.color ?? _getWalletColor(_type),
    );

    return FormPage(
      title: _isEditing ? l10n.editWallet : l10n.addWalletTypeTitle(_typeDisplayName(l10n, _type)),
      saving: _saving,
      planLimit: limit == null ? null : l10n.freePlanWalletLimit(limit),
      error: _error,
      onSave: _canSave ? _onSave : null,
      keypad: _openAmountField == null ? null : _buildAmountKeypad(),
      children: [
        FormCard(children: [
          FormTextField(
            leading: IconPickerButton(
              icon: icon,
              color: parseCategoryColor(color),
              onTap: () => _pickIcon(icon),
            ),
            label: l10n.walletName,
            controller: _nameController,
            hintText: l10n.walletNameHint,
            onChanged: (_) => setState(() {}),
          ),
          if (_hasCurrency) ...[
            const FormDivider(),
            FormFieldRow(
              icon: AppIcon.currency,
              label: l10n.currencyLabel,
              value: _selectedCurrency,
              // Đổi loại tiền khi ví đã có giao dịch là số dư sai, nên sửa ví thì chỉ hiện để biết.
              onTap: _isEditing ? null : _showCurrencyPicker,
            ),
          ],
          if (_type == WalletType.bank) ...[
            const FormDivider(),
            FormFieldRow(
              icon: AppIcon.bank,
              label: l10n.linkService,
              value: _bankController.text.isEmpty ? l10n.chooseBank : _bankController.text,
              isEmpty: _bankController.text.isEmpty,
              onTap: _showBankPicker,
            ),
          ],
        ]),
        FormCard(children: [
          if (_isCredit) ...[
            _buildAmountBox(label: l10n.creditLimit, field: 'limit'),
            const FormDivider(),
          ],
          _buildAmountBox(
            label: switch (_type) {
              WalletType.eWallet => l10n.currentAmount,
              WalletType.credit => l10n.creditOwedAtStart,
              _ => l10n.initialBalance,
            },
            field: 'balance',
          ),
          if (_isCredit) ...[
            FormHelpText(l10n.creditOwedHelp),
            const FormDivider(),
            _buildDayRow(
              l10n,
              icon: AppIcon.bill,
              label: l10n.statementDay,
              day: _statementDay,
              onPicked: (day) => _statementDay = day,
            ),
            const FormDivider(),
            _buildDayRow(
              l10n,
              icon: AppIcon.calendar,
              label: l10n.paymentDueDay,
              day: _paymentDueDay,
              onPicked: (day) => _paymentDueDay = day,
            ),
          ],
          if (_type == WalletType.savings) ...[
            const FormDivider(),
            _buildAmountBox(label: l10n.goalTarget, field: 'goal'),
            const FormDivider(),
            FormFieldRow(
              icon: AppIcon.calendar,
              label: l10n.endDate,
              value: _endDate == null ? l10n.noDeadlineSet : AppDateFormat.date(_endDate!),
              isEmpty: _endDate == null,
              onTap: _showDatePicker,
              onClear: () => setState(() => _endDate = null),
            ),
          ],
        ]),
        FormCard(children: [
          FormNoteRow(controller: _noteController, onChanged: () => setState(() {})),
          const FormDivider(),
          FormSwitchRow(
            icon: AppIcon.hide,
            title: l10n.excludeFromTotal,
            help: l10n.excludeFromTotalHelpTextShort,
            value: _excludeFromTotal,
            onChanged: (value) => setState(() => _excludeFromTotal = value),
          ),
        ]),
      ],
    );
  }

  /// Ví tiết kiệm cũng cần đơn vị tiền tệ và số dư ban đầu — chỉ khác ở chỗ có thêm
  /// mục tiêu và ngày kết thúc, nên gộp chung điều kiện với tiền mặt/ngân hàng.
  bool get _hasCurrency => _type != WalletType.eWallet;

  Widget _buildAmountBox({required String label, required String field}) {
    return AmountField(
      label: label,
      expression: _expressions[field]!,
      currency: _selectedCurrency,
      isOpen: _openAmountField == field,
      onTap: () => setState(() => _openAmountField = field),
      onClear: () => setState(() {
        _expressions[field] = '';
        _openAmountField = field;
      }),
    );
  }

  Widget _buildAmountKeypad() {
    final field = _openAmountField!;

    return AmountKeypad(
      expression: _expressions[field]!,
      currency: _selectedCurrency,
      onChanged: (value) => setState(() => _expressions[field] = value),
      onDone: () => setState(() {
        // Rút gọn phép tính thành kết quả cuối, giữ nguyên biểu thức thì người dùng
        // không biết cuối cùng mình ghi bao nhiêu.
        _expressions[field] =
            AmountKeypad.resolve(_expressions[field]!, currency: _selectedCurrency);
        _openAmountField = null;
      }),
    );
  }

  Widget _buildDayRow(
    AppLocalizations l10n, {
    required AppIcon icon,
    required String label,
    required int? day,
    required ValueChanged<int?> onPicked,
  }) =>
      FormFieldRow(
        icon: icon,
        label: label,
        value: day == null ? l10n.notSetYet : l10n.dayOfEveryMonth(day),
        isEmpty: day == null,
        onTap: () async {
          final picked = await showDayOfMonthPicker(context, title: label, selected: day);
          if (picked != null) setState(() => onPicked(picked));
        },
        onClear: () => setState(() => onPicked(null)),
      );

  void _showCurrencyPicker() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(l10n.currencyLabel),
            _CurrencyOptionList(
              selectedCode: _selectedCurrency,
              onPicked: (code) {
                setState(() => _selectedCurrency = code);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showBankPicker() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            SheetHeader(AppLocalizations.of(ctx)!.linkService),
            for (final bank in _banks)
              ListTile(
                leading: const AppIconTile(AppIcon.bank),
                title: Text(bank),
                trailing: bank == _bankController.text
                    ? Icon(Icons.check, color: AppTheme.primaryColor)
                    : null,
                onTap: () {
                  setState(() => _bankController.text = bank);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showDatePicker() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now().add(const Duration(days: 180)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  Future<void> _onSave() async {
    final balance = _isCredit ? -_amountOf('balance') : _amountOf('balance');
    final target = _type == WalletType.savings ? _amountOf('goal') : 0.0;

    setState(() {
      _saving = true;
      _error = null;
    });
    final cubit = context.read<WalletCubit>();
    final wallet = widget.wallet;

    if (wallet != null) {
      await cubit.updateWallet(
        wallet.id,
        UpdateWalletRequest(
          name: _nameController.text,
          icon: _icon,
          bankName: _bankController.text.isNotEmpty ? _bankController.text : null,
          // Luôn gửi note (kể cả rỗng): null nghĩa là "không đổi" theo quy ước
          // chung, còn ở đây người dùng có thể vừa xoá sạch ghi chú.
          note: _noteController.text,
          initialBalance: balance,
          excludeFromTotal: _excludeFromTotal,
          // 0 là sentinel "bỏ mục tiêu" (xem UpdateWalletRequest.targetAmount) — chỉ gửi
          // cho ví tiết kiệm, các loại ví khác không có hai ô này trên form nên không đổi.
          targetAmount: _type == WalletType.savings ? target : null,
          targetDate: _type == WalletType.savings
              ? (_endDate ?? UpdateWalletRequest.clearTargetDate)
              : null,
          creditLimit: _isCredit ? _amountOf('limit') : null,
          statementDay: _isCredit ? _statementDay ?? 0 : null,
          paymentDueDay: _isCredit ? _paymentDueDay ?? 0 : null,
        ),
      );
    } else {
      await cubit.createWallet(CreateWalletRequest(
        name: _nameController.text,
        currency: _selectedCurrency,
        walletType: _type.apiValue,
        bankName: _bankController.text.isNotEmpty ? _bankController.text : null,
        note: _noteController.text.isNotEmpty ? _noteController.text : null,
        initialBalance: balance,
        color: _getWalletColor(_type),
        icon: _icon,
        excludeFromTotal: _excludeFromTotal,
        targetAmount: target > 0 ? target : null,
        targetDate: _endDate,
        creditLimit: _isCredit ? _amountOf('limit') : null,
        statementDay: _statementDay,
        paymentDueDay: _paymentDueDay,
      ));
    }

    if (!mounted) return;

    final state = cubit.state;
    if (state is WalletError) {
      setState(() {
        _saving = false;
        _error = state.message;
      });
      AppLog.error('Không lưu được: ${state.message}');
      return;
    }

    AppLog.info(_isEditing ? 'Đã cập nhật' : 'Đã tạo ${_type.displayName.toLowerCase()}');

    if (widget.standalone) {
      // Mở thẳng một sheet (sửa ví, hoặc tạo mục tiêu mới từ danh sách mục tiêu) —
      // chỉ cần đóng đúng sheet này.
      Navigator.of(context).pop(true);
      return;
    }

    // Mở qua AddWalletPage (sheet chọn loại ví chồng lên trên): phải đóng cả hai sheet.
    Navigator.of(context).pop();
    Navigator.of(context).pop();
  }

  String _getWalletColor(WalletType type) {
    switch (type) {
      case WalletType.cash:
        return '#22C55E';
      case WalletType.bank:
        return '#14B8A6';
      case WalletType.eWallet:
        return '#EC4899';
      case WalletType.savings:
        return '#EF4444';
      case WalletType.credit:
        return '#6366F1';
    }
  }
}

/// Danh sách đơn vị tiền tệ trong bảng chọn — lấy từ API (`GET /api/currencies`) thay vì
/// hardcode ở client, để đổi danh sách chỉ cần sửa một chỗ phía server.
class _CurrencyOptionList extends StatefulWidget {
  final String selectedCode;
  final ValueChanged<String> onPicked;

  const _CurrencyOptionList({required this.selectedCode, required this.onPicked});

  @override
  State<_CurrencyOptionList> createState() => _CurrencyOptionListState();
}

class _CurrencyOptionListState extends State<_CurrencyOptionList> {
  late Future<List<Currency>> _future;

  @override
  void initState() {
    super.initState();
    _future = sl<CurrencyRepository>().getCurrencies();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<List<Currency>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.currencyListLoadError, style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() => _future = sl<CurrencyRepository>().getCurrencies()),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          );
        }

        final currencies = snapshot.data!;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final currency in currencies)
              ListTile(
                title: Text('${currency.code} - ${currencyName(currency.code, currency.name)}'),
                trailing: widget.selectedCode == currency.code
                    ? Icon(Icons.check, color: AppTheme.primaryColor)
                    : null,
                onTap: () => widget.onPicked(currency.code),
              ),
          ],
        );
      },
    );
  }
}