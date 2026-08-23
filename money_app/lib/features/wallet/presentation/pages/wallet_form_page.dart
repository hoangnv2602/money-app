import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/requests/create_wallet_request.dart';
import '../cubit/wallet_cubit.dart';
import '../../../transaction/presentation/widgets/amount_field.dart';
import '../../../transaction/presentation/widgets/amount_keypad.dart';
import '../../../../core/widgets/app_date_picker.dart';

class WalletFormPage extends StatelessWidget {
  final WalletType walletType;

  const WalletFormPage({super.key, required this.walletType});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WalletCubit>(),
      child: _WalletFormPageContent(walletType: walletType),
    );
  }
}

class _WalletFormPageContent extends StatefulWidget {
  final WalletType walletType;

  const _WalletFormPageContent({required this.walletType});

  @override
  State<_WalletFormPageContent> createState() => _WalletFormPageContentState();
}

class _WalletFormPageContentState extends State<_WalletFormPageContent> {
  final _nameController = TextEditingController();
  final _bankController = TextEditingController();

  /// Biểu thức đang gõ cho từng ô tiền — xem [AmountKeypad.expression].
  String _balanceExpression = '';
  String _goalExpression = '';

  /// Ô tiền nào đang mở bàn phím: 'balance', 'goal', hoặc null nếu chưa mở ô nào.
  /// Chỉ một bàn phím hiện tại một thời điểm, giống một bàn phím hệ thống chuyển ô.
  String? _openAmountField;

  String _selectedCurrency = 'VND';
  bool _excludeFromTotal = false;
  DateTime _endDate = DateTime.now().add(const Duration(days: 365));
  WalletType get _type => widget.walletType;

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
    super.dispose();
  }

  bool get _canSave => _nameController.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Thêm ${_type.displayName}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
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
                  _buildSectionLabel('Tên ví'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _nameController,
                    hint: 'VD: Tiền mặt',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 20),

                  if (_type == WalletType.cash || _type == WalletType.bank || _type == WalletType.savings) ...[
                    _buildSectionLabel('Đơn vị tiền tệ'),
                    const SizedBox(height: 8),
                    _buildCurrencySelector(),
                    const SizedBox(height: 20),
                  ],

                  if (_type == WalletType.cash || _type == WalletType.bank || _type == WalletType.savings) ...[
                    // AmountField tự vẽ nhãn bên trong ô, không cần nhãn riêng phía
                    // trên như các trường khác — giống cách trình bày ở màn Thêm
                    // giao dịch.
                    _buildAmountBox(label: 'Số dư ban đầu', field: 'balance'),
                    const SizedBox(height: 20),
                  ],

                  if (_type == WalletType.bank) ...[
                    _buildSectionLabel('Liên kết dịch vụ'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _bankController,
                      hint: 'Chọn ngân hàng',
                      readOnly: true,
                      suffix: const Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.textSecondary),
                      onTap: _showBankPicker,
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (_type == WalletType.savings) ...[
                    _buildAmountBox(label: 'Mục tiêu', field: 'goal'),
                    const SizedBox(height: 20),

                    _buildSectionLabel('Ngày kết thúc'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: TextEditingController(text: _formatDate(_endDate)),
                      hint: 'Chọn ngày',
                      readOnly: true,
                      suffix: const Icon(Icons.calendar_today_outlined, size: 20, color: AppTheme.textSecondary),
                      onTap: _showDatePicker,
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (_type == WalletType.eWallet) ...[
                    _buildAmountBox(label: 'Số tiền hiện có', field: 'balance'),
                    const SizedBox(height: 20),
                  ],

                  if (_type != WalletType.savings)
                    _buildToggleRow('Không tính vào tổng', 'Loại trừ ví này khỏi tổng số dư', _excludeFromTotal, (v) => setState(() => _excludeFromTotal = v)),

                  if (_type == WalletType.savings) ...[
                    _buildToggleRow('Không tính vào tổng', 'Loại trừ ví này khỏi tổng số dư', _excludeFromTotal, (v) => setState(() => _excludeFromTotal = v)),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          _buildSaveButton(),
          // Bàn phím số nằm dưới nút Lưu, giống bàn phím hệ thống trồi lên.
          if (_openAmountField != null) _buildAmountKeypad(),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary));
  }

  Widget _buildAmountBox({required String label, required String field}) {
    final isBalance = field == 'balance';
    final expression = isBalance ? _balanceExpression : _goalExpression;
    final isOpen = _openAmountField == field;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isOpen ? AppTheme.primaryColor : const Color(0xFFE2E8F0)),
      ),
      child: AmountField(
        label: label,
        expression: expression,
        currency: _selectedCurrency,
        isOpen: isOpen,
        onTap: () => setState(() => _openAmountField = field),
        onClear: () => setState(() {
          if (isBalance) {
            _balanceExpression = '';
          } else {
            _goalExpression = '';
          }
          _openAmountField = field;
        }),
      ),
    );
  }

  Widget _buildAmountKeypad() {
    final isBalance = _openAmountField == 'balance';
    final expression = isBalance ? _balanceExpression : _goalExpression;

    return AmountKeypad(
      expression: expression,
      onChanged: (value) => setState(() {
        if (isBalance) {
          _balanceExpression = value;
        } else {
          _goalExpression = value;
        }
      }),
      onDone: () => setState(() {
        // Rút gọn phép tính thành kết quả cuối, giữ nguyên biểu thức thì người dùng
        // không biết cuối cùng mình ghi bao nhiêu.
        final value = AmountKeypad.evaluate(expression);
        final resolved = value == 0 ? '' : value.toStringAsFixed(0);
        if (isBalance) {
          _balanceExpression = resolved;
        } else {
          _goalExpression = resolved;
        }
        _openAmountField = null;
      }),
    );
  }

  Widget _buildCurrencySelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Text(_selectedCurrency, style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => setState(() => _selectedCurrency = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'VND', child: Text('VND - Vietnamese Đồng')),
              const PopupMenuItem(value: 'USD', child: Text('USD - US Dollar')),
              const PopupMenuItem(value: 'EUR', child: Text('EUR - Euro')),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: const Icon(Icons.arrow_drop_down, color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool readOnly = false,
    bool obscureText = false,
    Widget? suffix,
    VoidCallback? onTap,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        obscureText: obscureText,
        onTap: onTap,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppTheme.textSecondary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: suffix,
        ),
      ),
    );
  }

  Widget _buildToggleRow(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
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

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
            child: const Text('Lưu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  void _showBankPicker() {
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
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            const Text('Liên kết dịch vụ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            ...ListTile.divideTiles(
              context: ctx,
              tiles: _banks.map((bank) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text(bank['icon'] as String, style: const TextStyle(fontSize: 24)),
                title: Text(bank['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  _bankController.text = bank['name'] as String;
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

  void _showDatePicker() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _endDate,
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

  void _onSave() {
    final balance = AmountKeypad.evaluate(_balanceExpression);
    // Ô "mục tiêu" và ngày kết thúc của ví tiết kiệm chưa đi tới đâu: cả WalletDto
    // lẫn CreateWalletRequest bên api/ đều không có hai trường này. Trước đây form vẫn
    // gửi lên và repository lặng lẽ bỏ đi — Map<String, dynamic> che mất chuyện đó.
    // Muốn dùng thì phải mở rộng hợp đồng ở api/ trước.
    context.read<WalletCubit>().createWallet(CreateWalletRequest(
          name: _nameController.text,
          currency: _selectedCurrency,
          walletType: _type.apiValue,
          bankName: _bankController.text.isNotEmpty ? _bankController.text : null,
          initialBalance: balance,
          color: _getWalletColor(_type),
          excludeFromTotal: _excludeFromTotal,
        ));
    context.pop();
    context.pop();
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
    }
  }
}