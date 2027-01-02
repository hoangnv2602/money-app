import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_page.dart';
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
import '../../../../core/utils/category_icon_set.dart';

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
  String? _error;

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
      child: BlocBuilder<WalletCubit, WalletState>(
          builder: (context, state) {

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

            return _buildForm(l10n, wallets);
          },
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n, List<Wallet> wallets) {
    final wallet = _wallet;

    return FormPage(
      title: l10n.balanceAdjustmentTitle,
      saving: _saving,
      error: _error,
      onSave: _canSave ? _onSave : null,
      keypad: _amountKeypadOpen ? _buildAmountKeypad() : null,
      children: [
        FormCard(children: [
          FormFieldRow(
            icon: AppIcon.wallet,
            leading: wallet == null ? null : WalletIconTile(wallet),
            label: l10n.account,
            value: wallet?.name ?? l10n.chooseWallet,
            isEmpty: wallet == null,
            onTap: () => _pickWallet(wallets),
            trailing: wallet == null
                ? null
                : MoneyText(
                    maxShare: 0.42,
                    AppMoneyFormat.currency(wallet.balance, wallet.currency),
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
          ),
          if (wallet != null) ...[
            const FormDivider(),
            AmountField(
              label: l10n.actualBalanceLabel,
              expression: _actualExpression,
              currency: wallet.currency,
              isOpen: _amountKeypadOpen,
              onTap: () => setState(() => _amountKeypadOpen = true),
              onClear: () => setState(() {
                _actualExpression = '';
                _amountKeypadOpen = true;
              }),
            ),
          ],
        ]),
        if (wallet != null) _buildPreview(l10n),
      ],
    );
  }

  Widget _buildAmountKeypad() {
    return AmountKeypad(
      expression: _actualExpression,
      currency: _wallet?.currency,
      onChanged: (value) => setState(() => _actualExpression = value),
      onDone: () => setState(() {
        _actualExpression = AmountKeypad.resolve(_actualExpression, currency: _wallet?.currency);
        _amountKeypadOpen = false;
      }),
    );
  }

  Widget _buildPreview(AppLocalizations l10n) {
    final unit = _wallet!.currency;

    // Chưa gõ số nào thì chưa có gì để so, đừng báo là đã khớp.
    String? message;
    Color? color;
    if (_actualExpression.isEmpty) {
      message = null;
    } else if (_diff == 0) {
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

    return FormNote(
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
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(message,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ],
        ],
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

    setState(() {
      _saving = true;
      _error = null;
    });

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
      final message = AppException.from(e).message;
      setState(() {
        _saving = false;
        _error = message;
      });
      AppLog.error(l10n.balanceAdjustmentFailedLog(message));
    }
  }
}
