import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';

/// Bàn phím nhập số tiền, thay cho bàn phím hệ thống.
///
/// Bàn phím hệ thống không hợp với việc nhập tiền: phím quá nhỏ, không có `000`, và
/// không tính được. Người dùng thường xuyên phải cộng vài khoản ("ăn trưa 45k + gửi xe
/// 5k") rồi mới ra số cần ghi — không có phép tính thì họ phải bấm máy tính ở app khác.
class AmountKeypad extends StatelessWidget {
  /// Biểu thức đang gõ, ví dụ `50000+3000`.
  final String expression;

  /// Loại tiền đang nhập, để kết quả phép tính không mang số lẻ mà loại tiền đó không có.
  final String? currency;

  final ValueChanged<String> onChanged;

  /// Bấm XONG: đóng bàn phím, số cuối cùng đã được chốt.
  final VoidCallback onDone;

  /// Thấp vừa đủ để bấm không trượt, phần còn lại nhường cho các ô của form.
  static const double _keyHeight = 44;
  static const double _keyRadius = 14;

  /// Màn hình thấp thì nút Lưu nhường chỗ khi bàn phím mở, nếu không ô số tiền không còn
  /// chỗ để hiện. Bấm XONG là nút Lưu trở lại.
  static bool coversSaveBar(BuildContext context) => MediaQuery.sizeOf(context).height < 640;

  const AmountKeypad({
    super.key,
    required this.expression,
    required this.currency,
    required this.onChanged,
    required this.onDone,
  });

  /// Gợi ý theo đúng những chữ số đang gõ, nhân thêm nghìn.
  ///
  /// Tiền Việt toàn số lớn: gõ "60" rồi chạm "60.000" nhanh hơn hẳn bấm thêm ba số 0.
  /// Chỉ gợi ý khi đang gõ một số thuần, chưa có phép tính nào.
  static List<double> suggestionsFor(String expression) {
    // Đang gõ số lẻ (12.5 USD) thì nhân nghìn không còn nghĩa gì.
    if (expression.isEmpty || expression.contains('.') || _hasOperator(expression)) {
      return const [];
    }

    final digits = expression.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) return const [];

    final base = double.tryParse(digits);
    if (base == null || base <= 0) return const [];

    return [base * 1000, base * 10000, base * 100000]
        .where((value) => value <= 1000000000)
        .toList();
  }

  static bool _hasOperator(String expression) =>
      expression.contains(RegExp(r'[+\-×÷]'));

  /// Tính giá trị của biểu thức. Trả 0 nếu đang gõ dở.
  ///
  /// Nhân chia làm trước cộng trừ, đúng như máy tính bỏ túi — gõ `2×3+1` phải ra 7.
  static double evaluate(String expression) {
    if (expression.isEmpty) return 0;

    final tokens = <String>[];
    final buffer = StringBuffer();

    for (final char in expression.split('')) {
      if ('+-×÷'.contains(char)) {
        // Dấu trừ ngay đầu hoặc ngay sau một dấu khác là dấu âm, không phải phép trừ.
        if (buffer.isEmpty && char == '-') {
          buffer.write(char);
          continue;
        }

        if (buffer.isEmpty) continue;

        tokens..add(buffer.toString())..add(char);
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }

    if (buffer.isNotEmpty) tokens.add(buffer.toString());
    if (tokens.isEmpty) return 0;

    // Vòng 1: nhân chia.
    final reduced = <String>[double.tryParse(tokens.first)?.toString() ?? '0'];

    for (var i = 1; i < tokens.length - 1; i += 2) {
      final op = tokens[i];
      final right = double.tryParse(tokens[i + 1]) ?? 0;

      if (op == '×' || op == '÷') {
        final left = double.parse(reduced.removeLast());
        // Chia cho 0 thì giữ nguyên vế trái thay vì cho ra vô cực.
        reduced.add((op == '×' ? left * right : (right == 0 ? left : left / right)).toString());
      } else {
        reduced..add(op)..add(right.toString());
      }
    }

    // Vòng 2: cộng trừ, từ trái sang phải.
    var result = double.parse(reduced.first);

    for (var i = 1; i < reduced.length - 1; i += 2) {
      final right = double.parse(reduced[i + 1]);
      result = reduced[i] == '+' ? result + right : result - right;
    }

    return result;
  }

  /// Kết quả phép tính viết lại thành số để gõ tiếp hoặc lưu.
  ///
  /// Giữ phần lẻ: làm tròn hết thì gõ 12.5 USD lại lưu thành 13. Riêng VND không có số lẻ,
  /// chia ba ra 33333.33 thì tròn lại.
  static String plain(double value, {String? currency}) {
    if (currency == 'VND') return value.toStringAsFixed(0);
    final text = value.toStringAsFixed(2);
    return text.endsWith('.00') ? text.substring(0, text.length - 3) : text;
  }

  /// Rút biểu thức thành kết quả cuối; rỗng nếu ra 0.
  static String resolve(String expression, {String? currency}) {
    final text = plain(evaluate(expression), currency: currency);
    return double.parse(text) == 0 ? '' : text;
  }

  /// Biểu thức đem hiển thị: chèn dấu phân cách nghìn cho từng số.
  static String format(String expression) {
    if (expression.isEmpty) return '0';

    return expression.replaceAllMapped(RegExp(r'\d+(\.\d*)?'), (match) {
      final text = match.group(0)!;
      final dot = text.indexOf('.');

      if (dot == -1) return AppMoneyFormat.decimal(int.parse(text).toDouble());

      // Giữ nguyên phần thập phân đang gõ dở (kể cả dấu chấm cuối).
      return '${AppMoneyFormat.decimal(int.parse(text.substring(0, dot)).toDouble())}${text.substring(dot)}';
    });
  }

  void _press(String key) {
    switch (key) {
      case 'C':
        onChanged('');
      case '⌫':
        if (expression.isNotEmpty) {
          onChanged(expression.substring(0, expression.length - 1));
        }
      case '+' || '-' || '×' || '÷':
        if (expression.isEmpty) return;
        // Đổi dấu vừa gõ thay vì xếp hai dấu cạnh nhau.
        final last = expression[expression.length - 1];
        onChanged('+-×÷'.contains(last)
            ? expression.substring(0, expression.length - 1) + key
            : expression + key);
      case '.':
        if (expression.isEmpty || expression.split(RegExp(r'[+\-×÷]')).last.contains('.')) {
          return;
        }
        onChanged(expression + key);
      default:
        onChanged(expression + key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = suggestionsFor(expression);

    // Người đọc từ phải sang trái vẫn dùng bàn phím số 7-8-9 từ trái sang.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: AppTheme.subtleColor,
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (suggestions.isNotEmpty) _buildSuggestions(suggestions),
              _buildRow(['C', '÷', '×', '⌫']),
              _buildRow(['7', '8', '9', '-']),
              _buildRow(['4', '5', '6', '+']),
              // XONG cao bằng hai hàng, giống bàn phím máy tính.
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          _buildRow(['1', '2', '3']),
                          _buildRow(['0', '000', '.']),
                        ],
                      ),
                    ),
                    Expanded(child: _buildDone(context)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestions(List<double> suggestions) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(3, 2, 3, 4),
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final value = suggestions[index];

          return GestureDetector(
            onTap: () => onChanged(value.toStringAsFixed(0)),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Text(
                AppMoneyFormat.decimal(value),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRow(List<String> keys) => Row(
        children: [for (final key in keys) Expanded(child: _buildKey(key))],
      );

  Widget _buildKey(String key) {
    final isOperator = '+-×÷C⌫'.contains(key) && key.length == 1;

    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(_keyRadius),
        child: InkWell(
          onTap: () => _press(key),
          borderRadius: BorderRadius.circular(_keyRadius),
          child: Container(
            height: _keyHeight,
            alignment: Alignment.center,
            child: key == '⌫'
                ? Icon(Icons.backspace_outlined,
                    size: 22, color: AppTheme.primaryColor)
                : Text(
                    key,
                    style: TextStyle(
                      fontSize: key == '000' ? 18 : 22,
                      fontWeight: FontWeight.w500,
                      color: isOperator ? AppTheme.primaryColor : AppTheme.textPrimary,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  /// Còn phép tính chưa ra kết quả thì nút hiện "=" và chỉ rút gọn biểu thức tại chỗ,
  /// không đóng bàn phím — bấm "=" xong vẫn có thể gõ tiếp. Hết phép tính (đã bấm "="
  /// hoặc người dùng tự xoá) thì nút trở lại "XONG" như cũ, bấm là chốt số và đóng.
  Widget _buildDone(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasOperator = _hasOperator(expression);

    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(_keyRadius),
        child: InkWell(
          onTap: hasOperator ? _evaluateInPlace : onDone,
          borderRadius: BorderRadius.circular(_keyRadius),
          child: Container(
            alignment: Alignment.center,
            child: Text(
              hasOperator ? '=' : l10n.keypadDone,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _evaluateInPlace() => onChanged(resolve(expression, currency: currency));
}
