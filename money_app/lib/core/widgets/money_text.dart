import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Số tiền luôn nằm trọn trên một dòng: dài quá thì thu nhỏ chữ.
///
/// Xuống dòng hay cắt bằng "…" đều biến nó thành một con số khác, còn để nguyên trong
/// [Row] thì số trăm tỷ đẩy tràn cả hàng.
class MoneyText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  /// Phần bề rộng màn hình được chiếm nhiều nhất. Đứng cạnh tên trong [Row] thì phải đặt:
  /// ở đó [Row] không giới hạn bề rộng nên không có gì để thu nhỏ theo.
  final double maxShare;

  const MoneyText(this.text, {super.key, this.style, this.maxShare = 1});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * maxShare,
      ),
      child: Padding(
        // Có chữ đứng trước thì chừa một khoảng, không thì tên dài dính liền vào số.
        padding: EdgeInsetsDirectional.only(start: maxShare < 1 ? 8 : 0),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(text, maxLines: 1, style: style),
        ),
      ),
    );
  }
}

/// Tên và số tiền cùng một dòng nếu đủ chỗ, không thì số tiền xuống dòng dưới — để số lớn
/// không ép tên thành "Tổn…".
class NameAndMoney extends StatelessWidget {
  final Widget name;
  final Widget money;

  const NameAndMoney({super.key, required this.name, required this.money});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [name, money],
      ),
    );
  }
}

/// Một dòng "nhãn … số tiền". Các tổng xếp thành từng dòng thế này chứ không xếp cột cạnh
/// nhau: chia đôi chia ba màn hình thì số lớn không đủ chỗ.
class MoneyRow extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final IconData? icon;
  final double labelSize;
  final double amountSize;

  const MoneyRow({
    super.key,
    required this.label,
    required this.amount,
    required this.color,
    this.icon,
    this.labelSize = 14,
    this.amountSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
        ],
        Text(label, style: TextStyle(color: AppTheme.textSecondary, fontSize: labelSize)),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: MoneyText(
              amount,
              style: TextStyle(color: color, fontSize: amountSize, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
