import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/settings/money_format_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';

/// Số mẫu chỉ dùng để hiện trước mặt người dùng cách mỗi tuỳ chọn trông ra sao — không
/// liên quan tới dữ liệu thật. Âm để bảng xem trước thấy luôn cả cách đánh dấu số âm.
const _previewAmount = -1999999.95;

/// Cấu hình chi tiết cách hiển thị số tiền toàn app: rút gọn số lớn, hiện/ẩn đơn vị
/// tiền, luôn hiện phần thập phân hay không, kiểu phân cách nghìn/thập phân, và cách
/// đánh dấu số âm. Mọi lựa chọn ở đây đi thẳng vào [MoneyFormatCubit] nên áp dụng ngay
/// cho toàn app (xem [AppMoneyFormat]), không riêng gì bảng xem trước ở đầu trang.
class MoneyDisplayStylePage extends StatelessWidget {
  const MoneyDisplayStylePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.moneyDisplayStyleLabel),
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
      ),
      body: BlocBuilder<MoneyFormatCubit, MoneyDisplayOptions>(
        bloc: sl<MoneyFormatCubit>(),
        builder: (context, options) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPreview(),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildSwitchRow(
                        label: l10n.moneyAbbreviateLabel,
                        value: options.abbreviate,
                        onChanged: (v) => sl<MoneyFormatCubit>().setAbbreviate(v),
                      ),
                      _buildDivider(),
                      _buildSwitchRow(
                        label: l10n.moneyShowCurrencyUnitLabel,
                        value: options.showCurrencyUnit,
                        onChanged: (v) => sl<MoneyFormatCubit>().setShowCurrencyUnit(v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildSectionLabel(l10n.moneyAlwaysShowDecimalsSection),
                const SizedBox(height: 8),
                _buildOptionCard([
                  _OptionSpec(
                    label: _decimalsSample(options, alwaysShow: true),
                    selected: options.alwaysShowDecimals,
                    onTap: () => sl<MoneyFormatCubit>().setAlwaysShowDecimals(true),
                  ),
                  _OptionSpec(
                    label: _decimalsSample(options, alwaysShow: false),
                    selected: !options.alwaysShowDecimals,
                    onTap: () => sl<MoneyFormatCubit>().setAlwaysShowDecimals(false),
                  ),
                ]),
                const SizedBox(height: 20),
                _buildSectionLabel(l10n.moneyDecimalSeparatorSection),
                const SizedBox(height: 8),
                _buildOptionCard([
                  for (final style in DecimalSeparatorStyle.values)
                    _OptionSpec(
                      label: _separatorSample(options, style),
                      selected: options.separatorStyle == style,
                      onTap: () => sl<MoneyFormatCubit>().setSeparatorStyle(style),
                    ),
                ]),
                const SizedBox(height: 20),
                _buildSectionLabel(l10n.moneyNegativeStyleSection),
                const SizedBox(height: 8),
                _buildOptionCard([
                  _OptionSpec(
                    label: l10n.moneyNegativeStyleDefault,
                    selected: options.negativeStyle == NegativeAmountStyle.defaultColor,
                    onTap: () => sl<MoneyFormatCubit>()
                        .setNegativeStyle(NegativeAmountStyle.defaultColor),
                  ),
                  _OptionSpec(
                    label: l10n.moneyNegativeStyleSign,
                    selected: options.negativeStyle == NegativeAmountStyle.plusMinusSign,
                    onTap: () => sl<MoneyFormatCubit>()
                        .setNegativeStyle(NegativeAmountStyle.plusMinusSign),
                  ),
                  _OptionSpec(
                    label: l10n.moneyNegativeStyleParentheses,
                    selected: options.negativeStyle == NegativeAmountStyle.parentheses,
                    onTap: () => sl<MoneyFormatCubit>()
                        .setNegativeStyle(NegativeAmountStyle.parentheses),
                  ),
                ]),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Text(
        AppMoneyFormat.decimal(_previewAmount),
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.red,
        ),
      ),
    );
  }

  /// "19.00" khi luôn hiện thập phân, "19" khi không — dùng đúng số mẫu tròn để thấy rõ
  /// khác biệt (số có lẻ thật thì vẫn hiện phần thập phân dù tắt cài đặt này).
  String _decimalsSample(MoneyDisplayOptions options, {required bool alwaysShow}) {
    final format = NumberFormat.decimalPattern(options.separatorStyle.numberFormatLocale)
      ..maximumFractionDigits = 2
      ..minimumFractionDigits = alwaysShow ? 2 : 0;
    return format.format(19);
  }

  String _separatorSample(MoneyDisplayOptions options, DecimalSeparatorStyle style) {
    final format = NumberFormat.decimalPattern(style.numberFormatLocale)
      ..maximumFractionDigits = 2
      ..minimumFractionDigits = options.alwaysShowDecimals ? 2 : 0;
    return format.format(1999.95);
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 15, color: AppTheme.textPrimary),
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

  Widget _buildOptionCard(List<_OptionSpec> options) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) _buildDivider(),
            _optionTile(options[i]),
          ],
        ],
      ),
    );
  }

  Widget _optionTile(_OptionSpec option) {
    return ListTile(
      title: Text(option.label),
      trailing: option.selected
          ? Icon(Icons.check, color: AppTheme.primaryColor)
          : null,
      onTap: option.onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 16, color: AppTheme.subtleColor);
  }
}

class _OptionSpec {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionSpec({
    required this.label,
    required this.selected,
    required this.onTap,
  });
}
