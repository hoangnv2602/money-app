import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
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
import '../../../../core/widgets/note_editor_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../currency/domain/entities/currency.dart';
import '../../../currency/domain/repositories/currency_repository.dart';
import '../../../../core/locale/system_names.dart';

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

  /// Null = không đặt hạn — khớp đúng cách mục tiêu tiết kiệm dùng trước đây.
  DateTime? _endDate;

  int? _statementDay;
  int? _paymentDueDay;

  bool _saving = false;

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

  final List<Map<String, dynamic>> _banks = [
    {'name': 'Vietcombank', 'icon': '🏦'},
    {'name': 'BIDV', 'icon': '🏦'},
    {'name': 'VietinBank', 'icon': '🏦'},
    {'name': 'ACB', 'icon': '🏦'},
    {'name': 'MB Bank', 'icon': '🏦'},
    {'name': 'TPBank', 'icon': '🏦'},
    {'name': 'Sacombank', 'icon': '🏦'},
    {'name': 'Shinhan Bank', 'icon': '🏦'},
    {'name': 'VPBank', 'icon': '🏦'},
    {'name': 'OCB', 'icon': '🏦'},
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          // Navigator.pop thay vì context.pop() của go_router: màn này khi sửa ví được
          // mở bằng Navigator.push thường (không qua route go_router), context.pop() sẽ
          // pop nhầm ngữ cảnh.
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _isEditing ? l10n.editWallet : l10n.addWalletTypeTitle(_typeDisplayName(l10n, _type)),
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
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
                  if (_reachedLimit case final limit?) ...[
                    FormErrorBox(l10n.freePlanWalletLimit(limit)),
                    const SizedBox(height: 16),
                  ],
                  FormCard(children: [
                    FormLabeledTextField(
                      icon: _typeIcon(_type),
                      iconColor: _typeColor(_type),
                      label: l10n.walletName,
                      controller: _nameController,
                      hintText: l10n.walletNameHint,
                      onChanged: (_) => setState(() {}),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  if (_hasCurrency) ...[
                    FormCard(children: [
                      _isEditing ? _buildReadOnlyCurrencyRow(l10n) : _buildCurrencyRow(l10n),
                    ]),
                    const SizedBox(height: 16),
                  ],

                  if (_hasBalance) ...[
                    FormCard(children: [
                      // AmountField tự vẽ nhãn bên trong ô, không cần nhãn riêng phía
                      // trên như các trường khác — giống cách trình bày ở màn Thêm
                      // giao dịch.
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
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Text(
                            l10n.creditOwedHelp,
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ),
                        const FormDivider(),
                        _buildDayRow(
                          l10n,
                          icon: Icons.receipt_long_outlined,
                          label: l10n.statementDay,
                          day: _statementDay,
                          onPicked: (day) => _statementDay = day,
                        ),
                        const FormDivider(),
                        _buildDayRow(
                          l10n,
                          icon: Icons.event_outlined,
                          label: l10n.paymentDueDay,
                          day: _paymentDueDay,
                          onPicked: (day) => _paymentDueDay = day,
                        ),
                      ],
                      if (_type == WalletType.bank) ...[
                        const FormDivider(),
                        FormFieldRow(
                          icon: Icons.account_balance_outlined,
                          label: l10n.linkService,
                          value: _bankController.text.isEmpty ? l10n.chooseBank : _bankController.text,
                          valueColor: _bankController.text.isEmpty ? AppTheme.textSecondary : null,
                          onTap: _showBankPicker,
                        ),
                      ],
                      if (_type == WalletType.savings) ...[
                        const FormDivider(),
                        _buildAmountBox(label: l10n.goalTarget, field: 'goal'),
                        const FormDivider(),
                        FormFieldRow(
                          icon: Icons.event_outlined,
                          label: l10n.endDate,
                          value: _endDate == null ? l10n.noDeadlineSet : _formatDate(_endDate!),
                          valueColor: _endDate == null ? AppTheme.textSecondary : null,
                          onTap: _showDatePicker,
                          trailing: _endDate == null
                              ? null
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    GestureDetector(
                                      onTap: () => setState(() => _endDate = null),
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
                  ],

                  FormCard(children: [
                    FormFieldRow(
                      icon: Icons.notes_outlined,
                      label: l10n.note,
                      value: _noteController.text.isEmpty ? l10n.noNoteYet : _noteController.text,
                      valueColor: _noteController.text.isEmpty ? AppTheme.textSecondary : null,
                      onTap: _showNoteEditor,
                      trailing: _noteController.text.isEmpty
                          ? null
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () => setState(() => _noteController.clear()),
                                  child: Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                                ),
                                const SizedBox(width: 8),
                                Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                              ],
                            ),
                    ),
                  ]),
                  const SizedBox(height: 16),

                  FormCard(children: [
                    _buildToggleRow(
                      l10n.excludeFromTotal,
                      l10n.excludeFromTotalHelpTextShort,
                      _excludeFromTotal,
                      (v) => setState(() => _excludeFromTotal = v),
                    ),
                  ]),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          if (_openAmountField == null || !AmountKeypad.coversSaveBar(context))
            _buildSaveButton(l10n),
          // Bàn phím số nằm dưới nút Lưu, giống bàn phím hệ thống trồi lên.
          if (_openAmountField != null) _buildAmountKeypad(),
        ],
      ),
    );
  }

  /// Ví tiết kiệm cũng cần đơn vị tiền tệ và số dư ban đầu — chỉ khác ở chỗ có thêm
  /// mục tiêu và ngày kết thúc, nên gộp chung điều kiện với tiền mặt/ngân hàng.
  bool get _hasCurrency => _type != WalletType.eWallet;
  bool get _hasBalance => true;

  IconData _typeIcon(WalletType type) {
    return switch (type) {
      WalletType.cash => Icons.payments_outlined,
      WalletType.bank => Icons.account_balance_outlined,
      WalletType.eWallet => Icons.smartphone_outlined,
      WalletType.savings => Icons.savings_outlined,
      WalletType.credit => Icons.credit_card,
    };
  }

  /// Cùng bảng màu với [_getWalletColor] (mã hex gửi lên server), chỉ khác kiểu dữ
  /// liệu — [Color] để vẽ, chuỗi hex để lưu.
  Color _typeColor(WalletType type) {
    return switch (type) {
      WalletType.cash => const Color(0xFF22C55E),
      WalletType.bank => const Color(0xFF14B8A6),
      WalletType.eWallet => const Color(0xFFEC4899),
      WalletType.savings => const Color(0xFFEF4444),
      WalletType.credit => const Color(0xFF6366F1),
    };
  }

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
    required IconData icon,
    required String label,
    required int? day,
    required ValueChanged<int?> onPicked,
  }) =>
      FormFieldRow(
        icon: icon,
        label: label,
        value: day == null ? l10n.notSetYet : l10n.dayOfEveryMonth(day),
        valueColor: day == null ? AppTheme.textSecondary : null,
        onTap: () async {
          final picked = await showDayOfMonthPicker(context, title: label, selected: day);
          if (picked != null) setState(() => onPicked(picked));
        },
        trailing: day == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => onPicked(null)),
                    child: Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                ],
              ),
      );

  /// Đổi đơn vị tiền tệ sau khi ví đã có giao dịch sẽ làm số dư sai lệch — sửa ví thì
  /// chỉ hiện để biết, không cho bấm đổi.
  Widget _buildReadOnlyCurrencyRow(AppLocalizations l10n) {
    return FormFieldRow(
      icon: Icons.currency_exchange,
      label: l10n.currencyLabel,
      value: _selectedCurrency,
    );
  }

  Widget _buildCurrencyRow(AppLocalizations l10n) {
    return FormFieldRow(
      icon: Icons.currency_exchange,
      label: l10n.currencyLabel,
      value: _selectedCurrency,
      onTap: _showCurrencyPicker,
    );
  }

  void _showCurrencyPicker() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                l10n.currencyLabel,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
            ),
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

  Widget _buildToggleRow(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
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
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _canSave ? _onSave : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _canSave ? AppTheme.primaryColor : AppTheme.textSecondary.withValues(alpha: 0.3),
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
                    child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                  )
                : Text(l10n.save, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  void _showBankPicker() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.borderColor, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            Text(l10n.linkService, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            ...ListTile.divideTiles(
              context: ctx,
              tiles: _banks.map((bank) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text(bank['icon'] as String, style: const TextStyle(fontSize: 24)),
                title: Text(bank['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  // Trước đây chỉ gán vào controller: đủ để cập nhật khi còn là
                  // TextField (tự nghe controller), nhưng dòng hiện chọn ngân hàng
                  // giờ là FormFieldRow đọc `.text` một lần lúc build — không có
                  // setState thì chọn xong màn hình vẫn hiện "Chọn ngân hàng".
                  setState(() => _bankController.text = bank['name'] as String);
                  Navigator.pop(ctx);
                },
              )),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _showNoteEditor() async {
    final result = await showNoteEditor(context, initialText: _noteController.text);
    if (result != null) setState(() => _noteController.text = result);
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _onSave() async {
    final balance = _isCredit ? -_amountOf('balance') : _amountOf('balance');
    final target = _type == WalletType.savings ? _amountOf('goal') : 0.0;

    setState(() => _saving = true);
    final cubit = context.read<WalletCubit>();
    final wallet = widget.wallet;

    if (wallet != null) {
      await cubit.updateWallet(
        wallet.id,
        UpdateWalletRequest(
          name: _nameController.text,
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
      setState(() => _saving = false);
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