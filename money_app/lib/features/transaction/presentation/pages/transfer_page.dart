import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../cubit/transaction_cubit.dart';
import '../widgets/amount_field.dart';
import '../widgets/amount_keypad.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/requests/create_transfer_request.dart';

/// Chuyển tiền giữa hai ví của chính người dùng.
///
/// Server ghi hai vế đối ứng (chuyển đi / nhận về) cùng một mã nhóm và loại chúng khỏi
/// thống kê thu-chi — tiền chỉ dịch chuyển trong nội bộ, không phải khoản thu hay chi.
class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  late final TransactionCubit _transactionCubit;
  late final WalletCubit _walletCubit;

  final _noteController = TextEditingController();

  /// Biểu thức đang gõ cho từng ô tiền — xem [AmountKeypad.expression].
  String _amountExpression = '';
  String _receivedExpression = '';

  /// Ô tiền nào đang mở bàn phím: 'amount', 'received', hoặc null nếu chưa mở ô nào.
  /// Chỉ một bàn phím hiện tại một thời điểm, giống một bàn phím hệ thống chuyển ô.
  String? _openAmountField;

  Wallet? _fromWallet;
  Wallet? _toWallet;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _transactionCubit = sl<TransactionCubit>();
    _walletCubit = sl<WalletCubit>()..loadWallets();
  }

  @override
  void dispose() {
    _noteController.dispose();
    _transactionCubit.close();
    _walletCubit.close();
    super.dispose();
  }

  double get _amount => AmountKeypad.evaluate(_amountExpression);

  double? get _receivedAmount =>
      _receivedExpression.isEmpty ? null : AmountKeypad.evaluate(_receivedExpression);

  /// Hai ví khác loại tiền thì app không thể tự quy đổi (không có tỷ giá),
  /// nên bắt buộc người dùng nhập số tiền thực nhận.
  bool get _needsReceivedAmount =>
      _fromWallet != null &&
      _toWallet != null &&
      _fromWallet!.currency != _toWallet!.currency;

  bool get _canSave {
    if (_saving) return false;
    if (_fromWallet == null || _toWallet == null) return false;
    if (_fromWallet!.id == _toWallet!.id) return false;
    if (_amount <= 0) return false;
    if (_needsReceivedAmount && (_receivedAmount == null || _receivedAmount! <= 0)) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionCubit>.value(value: _transactionCubit),
        BlocProvider<WalletCubit>.value(value: _walletCubit),
      ],
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Chuyển tiền',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<WalletCubit, WalletState>(
          builder: (context, state) {
            if (state is WalletLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final wallets = state is WalletLoaded ? state.wallets : <Wallet>[];

            // Chuyển tiền cần ít nhất hai ví; nói thẳng thay vì hiện form bấm không được.
            if (wallets.length < 2) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Cần ít nhất 2 ví để chuyển tiền.\nHãy tạo thêm ví trước.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              );
            }

            return _buildForm(context, wallets);
          },
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<Wallet> wallets) {
    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCard([
                  _buildWalletRow(
                    label: 'Từ ví',
                    wallet: _fromWallet,
                    format: format,
                    onTap: () => _pickWallet(
                      context,
                      wallets,
                      title: 'Chuyển từ ví',
                      onSelected: (w) => setState(() {
                        _fromWallet = w;
                        // Không cho trùng ví: chọn lại vế còn lại nếu bị đụng.
                        if (_toWallet?.id == w.id) _toWallet = null;
                      }),
                    ),
                  ),
                  const Divider(height: 1, indent: 64),
                  _buildWalletRow(
                    label: 'Đến ví',
                    wallet: _toWallet,
                    format: format,
                    onTap: () => _pickWallet(
                      context,
                      wallets.where((w) => w.id != _fromWallet?.id).toList(),
                      title: 'Chuyển đến ví',
                      onSelected: (w) => setState(() => _toWallet = w),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                _buildCard([
                  AmountField(
                    label: 'Số tiền chuyển',
                    expression: _amountExpression,
                    currency: _fromWallet?.currency ?? 'VND',
                    isOpen: _openAmountField == 'amount',
                    onTap: () => setState(() => _openAmountField = 'amount'),
                    onClear: () => setState(() {
                      _amountExpression = '';
                      _openAmountField = 'amount';
                    }),
                  ),
                  if (_needsReceivedAmount) ...[
                    const Divider(height: 1, indent: 16),
                    AmountField(
                      label: 'Số tiền nhận',
                      expression: _receivedExpression,
                      currency: _toWallet?.currency ?? 'VND',
                      isOpen: _openAmountField == 'received',
                      onTap: () => setState(() => _openAmountField = 'received'),
                      onClear: () => setState(() {
                        _receivedExpression = '';
                        _openAmountField = 'received';
                      }),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Text(
                        'Hai ví khác loại tiền (${_fromWallet!.currency} → '
                        '${_toWallet!.currency}) nên phải tự nhập số tiền thực nhận.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 16),
                _buildCard([
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined,
                        color: AppTheme.textSecondary, size: 20),
                    title: const Text('Ngày chuyển'),
                    trailing: Text(
                      DateFormat('dd/MM/yyyy').format(_date),
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: _pickDate,
                  ),
                  const Divider(height: 1, indent: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        hintText: 'Ghi chú (tuỳ chọn)',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                if (_fromWallet != null && _toWallet != null && _amount > 0)
                  _buildPreview(format),
              ],
            ),
          ),
        ),
        _buildSaveBar(context),
        // Bàn phím số nằm dưới nút Lưu, giống bàn phím hệ thống trồi lên.
        if (_openAmountField != null) _buildAmountKeypad(),
      ],
    );
  }

  Widget _buildAmountKeypad() {
    final isAmount = _openAmountField == 'amount';
    final expression = isAmount ? _amountExpression : _receivedExpression;

    return AmountKeypad(
      expression: expression,
      onChanged: (value) => setState(() {
        if (isAmount) {
          _amountExpression = value;
        } else {
          _receivedExpression = value;
        }
      }),
      onDone: () => setState(() {
        // Rút gọn phép tính thành kết quả cuối, giữ nguyên biểu thức thì người dùng
        // không biết cuối cùng mình ghi bao nhiêu.
        final value = AmountKeypad.evaluate(expression);
        final resolved = value == 0 ? '' : value.toStringAsFixed(0);
        if (isAmount) {
          _amountExpression = resolved;
        } else {
          _receivedExpression = resolved;
        }
        _openAmountField = null;
      }),
    );
  }

  /// Xem trước số dư hai ví sau khi chuyển — để người dùng phát hiện nhầm ví trước khi lưu.
  Widget _buildPreview(NumberFormat format) {
    final received = _receivedAmount ?? _amount;
    final fromAfter = _fromWallet!.balance - _amount;
    final toAfter = _toWallet!.balance + received;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sau khi chuyển',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          _buildPreviewRow(_fromWallet!, fromAfter, format),
          const SizedBox(height: 4),
          _buildPreviewRow(_toWallet!, toAfter, format),
        ],
      ),
    );
  }

  Widget _buildPreviewRow(Wallet wallet, double after, NumberFormat format) {
    final unit = wallet.currency == 'VND' ? 'đ' : wallet.currency;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(wallet.name, style: const TextStyle(fontSize: 13)),
        Text(
          '${format.format(after)} $unit',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            // Số dư âm sau khi chuyển vẫn cho phép, chỉ cảnh báo bằng màu.
            color: after < 0 ? Colors.red : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildWalletRow({
    required String label,
    required Wallet? wallet,
    required NumberFormat format,
    required VoidCallback onTap,
  }) {
    final unit = wallet == null
        ? ''
        : (wallet.currency == 'VND' ? 'đ' : wallet.currency);

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          label == 'Từ ví' ? Icons.arrow_upward : Icons.arrow_downward,
          color: AppTheme.primaryColor,
          size: 20,
        ),
      ),
      title: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      subtitle: Text(
        wallet?.name ?? 'Chọn ví',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: wallet == null ? AppTheme.textSecondary : AppTheme.textPrimary,
        ),
      ),
      trailing: wallet == null
          ? const Icon(Icons.chevron_right, color: AppTheme.textSecondary)
          : Text(
              '${format.format(wallet.balance)} $unit',
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
    );
  }

  Widget _buildSaveBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
                : const Text(
                    'Chuyển tiền',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickWallet(
    BuildContext context,
    List<Wallet> wallets, {
    required String title,
    required void Function(Wallet) onSelected,
  }) async {
    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: wallets
                      .map((w) => ListTile(
                            title: Text(w.name),
                            subtitle: Text(
                              '${format.format(w.balance)} '
                              '${w.currency == 'VND' ? 'đ' : w.currency}',
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              onSelected(w);
                            },
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _onSave(BuildContext context) async {
    final navigator = Navigator.of(context);

    setState(() => _saving = true);

    try {
      await _transactionCubit.transfer(CreateTransferRequest(
        fromWalletId: _fromWallet!.id,
        toWalletId: _toWallet!.id,
        amount: _amount,
        receivedAmount: _needsReceivedAmount ? _receivedAmount : null,
        transactionDate: _date,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      ));

      if (!mounted) return;
      AppLog.info('Đã chuyển tiền');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;

      // Giữ nguyên form để sửa rồi thử lại.
      setState(() => _saving = false);
      AppLog.error('Không chuyển được: ${AppException.from(e).message}');
    }
  }

}
