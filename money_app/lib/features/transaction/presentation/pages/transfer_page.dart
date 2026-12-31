import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_date_format.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../cubit/transaction_cubit.dart';
import '../widgets/amount_field.dart';
import '../widgets/amount_keypad.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../domain/requests/create_transfer_request.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

/// Chuyển tiền giữa hai ví của chính người dùng.
///
/// Server ghi hai vế đối ứng (chuyển đi / nhận về) cùng một mã nhóm và loại chúng khỏi
/// thống kê thu-chi — tiền chỉ dịch chuyển trong nội bộ, không phải khoản thu hay chi.
class TransferPage extends StatefulWidget {
  /// Ví nguồn chọn sẵn khi mở từ chi tiết một ví cụ thể — null thì người dùng tự chọn.
  final String? fromWalletId;

  const TransferPage({super.key, this.fromWalletId});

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
    final l10n = AppLocalizations.of(context)!;

    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionCubit>.value(value: _transactionCubit),
        BlocProvider<WalletCubit>.value(value: _walletCubit),
      ],
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppTheme.cardColor,
          elevation: 0,
          title: Text(
            l10n.transfer,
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

            // Chọn sẵn ví nguồn khi mở từ chi tiết một ví — chỉ set một lần nên đợi
            // wallets nạp xong rồi gán sau khi frame này vẽ xong, tránh setState giữa
            // lúc build.
            if (_fromWallet == null && widget.fromWalletId != null) {
              final match = wallets.where((w) => w.id == widget.fromWalletId).toList();
              if (match.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _fromWallet == null) setState(() => _fromWallet = match.first);
                });
              }
            }

            // Chuyển tiền cần ít nhất hai ví; nói thẳng thay vì hiện form bấm không được.
            if (wallets.length < 2) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.needAtLeastTwoWallets,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              );
            }

            return _buildForm(context, l10n, wallets);
          },
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, AppLocalizations l10n, List<Wallet> wallets) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FormCard(children: [
                  _buildWalletRow(
                    label: l10n.fromWallet,
                    isFrom: true,
                    wallet: _fromWallet,
                    chooseWalletLabel: l10n.chooseWallet,
                    onTap: () => _pickWallet(
                      wallets,
                      title: l10n.transferFromWalletTitle,
                      onSelected: (w) => setState(() {
                        _fromWallet = w;
                        // Không cho trùng ví: chọn lại vế còn lại nếu bị đụng.
                        if (_toWallet?.id == w.id) _toWallet = null;
                      }),
                    ),
                  ),
                  const FormDivider(indent: 68),
                  _buildWalletRow(
                    label: l10n.toWallet,
                    isFrom: false,
                    wallet: _toWallet,
                    chooseWalletLabel: l10n.chooseWallet,
                    onTap: () => _pickWallet(
                      wallets.where((w) => w.id != _fromWallet?.id).toList(),
                      title: l10n.transferToWalletTitle,
                      onSelected: (w) => setState(() => _toWallet = w),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                FormCard(children: [
                  AmountField(
                    label: l10n.transferAmount,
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
                    const FormDivider(),
                    AmountField(
                      label: l10n.receivedAmount,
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
                        l10n.differentCurrencyWarning(
                            _fromWallet!.currency, _toWallet!.currency),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 16),
                FormCard(children: [
                  FormFieldRow(
                    icon: Icons.calendar_today_outlined,
                    label: l10n.transferDate,
                    value: AppDateFormat.date(_date),
                    onTap: _pickDate,
                  ),
                  const FormDivider(),
                  FormTextField(
                    icon: Icons.notes_outlined,
                    controller: _noteController,
                    hintText: l10n.noteOptionalHint,
                  ),
                ]),
                const SizedBox(height: 16),
                if (_fromWallet != null && _toWallet != null && _amount > 0)
                  _buildPreview(l10n),
              ],
            ),
          ),
        ),
        if (_openAmountField == null || !AmountKeypad.coversSaveBar(context))
          _buildSaveBar(context, l10n),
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
        final resolved = value == 0 ? '' : AmountKeypad.plain(
                value,
                currency: (isAmount ? _fromWallet : _toWallet)?.currency,
              );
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
  Widget _buildPreview(AppLocalizations l10n) {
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
          Text(
            l10n.afterTransfer,
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          _buildPreviewRow(_fromWallet!, fromAfter),
          const SizedBox(height: 4),
          _buildPreviewRow(_toWallet!, toAfter),
        ],
      ),
    );
  }

  Widget _buildPreviewRow(Wallet wallet, double after) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            wallet.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
        ),
        const SizedBox(width: 12),
        MoneyText(
          maxShare: 0.5,
          AppMoneyFormat.currency(after, wallet.currency),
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

  Widget _buildWalletRow({
    required String label,
    required bool isFrom,
    required Wallet? wallet,
    required String chooseWalletLabel,
    required VoidCallback onTap,
  }) {
    return FormFieldRow(
      icon: isFrom ? Icons.arrow_upward : Icons.arrow_downward,
      label: label,
      value: wallet?.name ?? chooseWalletLabel,
      valueColor: wallet == null ? AppTheme.textSecondary : null,
      onTap: onTap,
      trailing: wallet == null
          ? null
          : MoneyText(
              maxShare: 0.42,
              AppMoneyFormat.currency(wallet.balance, wallet.currency),
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
    );
  }

  Widget _buildSaveBar(BuildContext context, AppLocalizations l10n) {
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
                    l10n.transfer,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickWallet(
    List<Wallet> wallets, {
    required String title,
    required void Function(Wallet) onSelected,
  }) async {
    final picked = await showWalletPicker(context: context, wallets: wallets, title: title);
    if (picked != null) onSelected(picked);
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
