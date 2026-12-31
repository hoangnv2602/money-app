import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../cubit/transaction_cubit.dart';
import '../widgets/amount_field.dart';
import '../widgets/amount_keypad.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../domain/entities/transaction.dart' as domain;
import '../../domain/requests/create_transaction_request.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

/// Vá lại số dư một ví cho khớp thực tế (ví dụ người dùng quên ghi một khoản chi).
///
/// Không có cột "Balance" để sửa trực tiếp — số dư luôn là InitialBalance + tổng phát
/// sinh (xem CLAUDE.md gốc). Vì vậy "điều chỉnh" thực chất là tạo một giao dịch mới với
/// loại [domain.TransactionType.adjustmentIncrease]/[domain.TransactionType.adjustmentDecrease],
/// mang đúng phần chênh lệch — hai loại này bị loại khỏi mọi thống kê thu/chi, giống hệt
/// hai vế chuyển ví, để không thổi phồng "Thu nhập ròng" của kỳ chỉ vì một lần vá số.
class BalanceAdjustmentPage extends StatefulWidget {
  /// Ví chọn sẵn khi mở từ sổ giao dịch đang lọc theo đúng một ví — null thì người dùng
  /// tự chọn (mở từ chỗ đang xem gộp "Tất cả ví").
  final String? walletId;

  const BalanceAdjustmentPage({super.key, this.walletId});

  @override
  State<BalanceAdjustmentPage> createState() => _BalanceAdjustmentPageState();
}

class _BalanceAdjustmentPageState extends State<BalanceAdjustmentPage> {
  late final TransactionCubit _transactionCubit;
  late final WalletCubit _walletCubit;

  Wallet? _wallet;
  String _actualExpression = '';
  bool _amountKeypadOpen = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _transactionCubit = sl<TransactionCubit>();
    _walletCubit = sl<WalletCubit>()..loadWallets();
  }

  @override
  void dispose() {
    _transactionCubit.close();
    _walletCubit.close();
    super.dispose();
  }

  double get _actualBalance => AmountKeypad.evaluate(_actualExpression);

  /// Dương là tăng, âm là giảm. Đơn vị hiển thị (không phải lưu trữ) — chỉ dùng để so
  /// sánh và hiển thị, việc tạo giao dịch tự lấy trị tuyệt đối.
  double get _diff => _actualBalance - (_wallet?.balance ?? 0);

  bool get _canSave =>
      !_saving && _wallet != null && _actualExpression.isNotEmpty && _diff != 0;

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
            l10n.balanceAdjustmentTitle,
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

            // Chọn sẵn đúng ví đang lọc ở sổ giao dịch, một lần duy nhất.
            if (_wallet == null && widget.walletId != null) {
              final match = wallets.where((w) => w.id == widget.walletId).toList();
              if (match.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _wallet == null) setState(() => _wallet = match.first);
                });
              }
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
                  FormFieldRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: l10n.chooseAccount,
                    value: _wallet?.name ?? l10n.chooseWallet,
                    valueColor: _wallet == null ? AppTheme.textSecondary : null,
                    onTap: () => _pickWallet(wallets),
                    trailing: _wallet == null
                        ? null
                        : MoneyText(
                            maxShare: 0.42,
                            AppMoneyFormat.currency(_wallet!.balance, _wallet!.currency),
                            style: TextStyle(
                                fontSize: 13, color: AppTheme.textSecondary),
                          ),
                  ),
                ]),
                if (_wallet != null) ...[
                  const SizedBox(height: 16),
                  FormCard(children: [
                    AmountField(
                      label: l10n.actualBalanceLabel,
                      expression: _actualExpression,
                      currency: _wallet!.currency,
                      isOpen: _amountKeypadOpen,
                      onTap: () => setState(() => _amountKeypadOpen = true),
                      onClear: () => setState(() {
                        _actualExpression = '';
                        _amountKeypadOpen = true;
                      }),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildPreview(l10n),
                ],
              ],
            ),
          ),
        ),
        if (!_amountKeypadOpen || !AmountKeypad.coversSaveBar(context))
          _buildSaveBar(l10n),
        // Bàn phím số nằm dưới nút Lưu, giống mọi ô nhập tiền khác trong app.
        if (_amountKeypadOpen) _buildAmountKeypad(),
      ],
    );
  }

  Widget _buildAmountKeypad() {
    return AmountKeypad(
      expression: _actualExpression,
      onChanged: (value) => setState(() => _actualExpression = value),
      onDone: () => setState(() {
        final value = AmountKeypad.evaluate(_actualExpression);
        _actualExpression = value == 0 ? '' : AmountKeypad.plain(value, currency: _wallet?.currency);
        _amountKeypadOpen = false;
      }),
    );
  }

  Widget _buildPreview(AppLocalizations l10n) {
    final unit = _wallet!.currency;

    String message;
    Color color;
    if (_actualExpression.isEmpty || _diff == 0) {
      message = l10n.balanceAlreadyMatchesMessage;
      color = AppTheme.textSecondary;
    } else if (_diff > 0) {
      message = l10n.balanceAdjustmentIncreasePreview(
          AppMoneyFormat.currency(_diff, unit));
      color = AppTheme.successColor;
    } else {
      message = l10n.balanceAdjustmentDecreasePreview(
          AppMoneyFormat.currency(_diff.abs(), unit));
      color = AppTheme.errorColor;
    }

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.currentBalanceLabel,
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              MoneyText(
                maxShare: 0.5,
                AppMoneyFormat.currency(_wallet!.balance, unit),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildSaveBar(AppLocalizations l10n) {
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
                : Text(l10n.save,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  Future<void> _pickWallet(List<Wallet> wallets) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showWalletPicker(
      context: context,
      wallets: wallets,
      selected: _wallet,
      title: l10n.chooseWalletToAdjustTitle,
    );

    if (picked != null) {
      setState(() {
        _wallet = picked;
        // Đổi ví thì số vừa gõ không còn nghĩa gì với ví mới.
        _actualExpression = '';
      });
    }
  }

  Future<void> _onSave() async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final diff = _diff;
    final wallet = _wallet!;

    setState(() => _saving = true);

    try {
      await _transactionCubit.addTransaction(CreateTransactionRequest(
        walletId: wallet.id,
        categoryId: null,
        description: l10n.balanceAdjustmentTitle,
        amount: diff.abs(),
        transactionType: (diff > 0
                ? domain.TransactionType.adjustmentIncrease
                : domain.TransactionType.adjustmentDecrease)
            .value,
        transactionDate: DateTime.now(),
      ));

      if (!mounted) return;
      AppLog.info(l10n.balanceAdjustmentSavedLog);
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;

      // Giữ nguyên form để sửa rồi thử lại, không đóng trang.
      setState(() => _saving = false);
      AppLog.error(l10n.balanceAdjustmentFailedLog(AppException.from(e).message));
    }
  }
}
