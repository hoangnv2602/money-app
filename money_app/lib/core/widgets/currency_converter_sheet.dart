import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../di/injection.dart';
import '../errors/app_exception.dart';
import '../exchange_rate/exchange_rate_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_log.dart';
import '../../l10n/app_localizations.dart';

/// Ba loại tiền app hỗ trợ — trùng danh sách ở màn chọn loại tiền của ví
/// (`wallet_form_page.dart`).
const _supportedCurrencies = ['VND', 'USD', 'EUR'];

/// Mở bảng "Quy đổi tỉ giá": người dùng nhập số tiền bằng một loại tiền khác, app gọi
/// API tỉ giá rồi trả về số tiền tương ứng ở [targetCurrency] — chỗ gọi tự quyết định
/// làm gì với số đó (thường là điền vào ô Số tiền đang mở).
///
/// Chỉ là trợ giúp nhập liệu: kết quả không tự ghi vào số dư/tổng đã lưu, và người
/// dùng vẫn sửa được số sau khi điền — app không có tỷ giá cho các phép tính đó, xem
/// "Ba quy tắc về tiền" ở CLAUDE.md.
Future<double?> showCurrencyConverterSheet({
  required BuildContext context,
  required String targetCurrency,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _CurrencyConverterSheet(targetCurrency: targetCurrency),
  );
}

class _CurrencyConverterSheet extends StatefulWidget {
  final String targetCurrency;

  const _CurrencyConverterSheet({required this.targetCurrency});

  @override
  State<_CurrencyConverterSheet> createState() => _CurrencyConverterSheetState();
}

class _CurrencyConverterSheetState extends State<_CurrencyConverterSheet> {
  late String _fromCurrency;
  final _amountController = TextEditingController();
  bool _loading = false;

  /// Null khi chưa hỏi tỉ giá, hoặc vừa đổi loại tiền/số tiền — bấm nút là hỏi lại,
  /// không tự động gọi API mỗi lần gõ một ký tự.
  double? _rate;

  @override
  void initState() {
    super.initState();
    _fromCurrency = _supportedCurrencies.firstWhere(
      (c) => c != widget.targetCurrency,
      orElse: () => _supportedCurrencies.first,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double? get _sourceAmount => double.tryParse(_amountController.text.replaceAll(',', '.'));

  double? get _convertedAmount {
    final amount = _sourceAmount;
    final rate = _rate;
    if (amount == null || rate == null) return null;
    return amount * rate;
  }

  Future<void> _fetchRate() async {
    setState(() => _loading = true);

    try {
      final rate = await sl<ExchangeRateService>().getRate(_fromCurrency, widget.targetCurrency);
      if (!mounted) return;
      setState(() => _rate = rate);
    } catch (e) {
      if (!mounted) return;
      AppLog.error('Không lấy được tỉ giá: ${AppException.from(e).message}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final converted = _convertedAmount;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.convertCurrencyTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.convertFromLabel,
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final currency in _supportedCurrencies)
                  if (currency != widget.targetCurrency)
                    ChoiceChip(
                      label: Text(currency),
                      selected: _fromCurrency == currency,
                      onSelected: (_) => setState(() {
                        _fromCurrency = currency;
                        _rate = null;
                      }),
                    ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() => _rate = null),
              decoration: InputDecoration(
                hintText: l10n.convertAmountHint,
                suffixText: _fromCurrency,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (converted != null)
              Text(
                l10n.convertResultLabel(
                  NumberFormat.decimalPattern().format(converted),
                  widget.targetCurrency,
                ),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _loading || _sourceAmount == null
                    ? null
                    : (converted == null
                        ? _fetchRate
                        : () => Navigator.pop(context, converted)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppTheme.textSecondary.withValues(alpha: 0.1),
                  disabledForegroundColor: AppTheme.textSecondary,
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(converted == null ? l10n.checkRateAction : l10n.applyAction),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.convertHelperNote,
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
