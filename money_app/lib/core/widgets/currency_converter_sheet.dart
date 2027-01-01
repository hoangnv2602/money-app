import 'package:flutter/material.dart';

import '../di/injection.dart';
import '../errors/app_exception.dart';
import '../exchange_rate/exchange_rate_service.dart';
import '../theme/app_theme.dart';
import 'sheet_header.dart';
import '../utils/app_log.dart';
import '../utils/app_money_format.dart';
import '../../features/currency/domain/repositories/currency_repository.dart';
import '../../l10n/app_localizations.dart';

/// Dùng khi chưa tải được danh sách từ server.
const _fallbackCurrencies = ['USD', 'EUR', 'VND'];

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
  List<String> _currencies = _fallbackCurrencies;
  final _amountController = TextEditingController();
  bool _loading = false;

  /// Null khi chưa hỏi tỉ giá, hoặc vừa đổi loại tiền/số tiền — bấm nút là hỏi lại,
  /// không tự động gọi API mỗi lần gõ một ký tự.
  double? _rate;

  @override
  void initState() {
    super.initState();
    _fromCurrency = _fallbackCurrencies.firstWhere((c) => c != widget.targetCurrency);
    _loadCurrencies();
  }

  Future<void> _loadCurrencies() async {
    try {
      final currencies = await sl<CurrencyRepository>().getCurrencies();
      if (mounted) setState(() => _currencies = [for (final c in currencies) c.code]);
    } catch (_) {
      // Không có mạng thì cũng không lấy được tỉ giá; nút bấm sẽ báo lỗi đó.
    }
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
        padding: EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(l10n.convertCurrencyTitle, padding: EdgeInsets.zero),
            const SizedBox(height: 16),
            Text(l10n.convertFromLabel,
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _fromCurrency,
              isExpanded: true,
              menuMaxHeight: 320,
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
              items: [
                for (final currency in {_fromCurrency, ..._currencies})
                  if (currency != widget.targetCurrency)
                    DropdownMenuItem(value: currency, child: Text(currency)),
              ],
              onChanged: (currency) => setState(() {
                _fromCurrency = currency!;
                _rate = null;
              }),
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
                  AppMoneyFormat.decimal(converted),
                  widget.targetCurrency,
                ),
                style: TextStyle(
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
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
