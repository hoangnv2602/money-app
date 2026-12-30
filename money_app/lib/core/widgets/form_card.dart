import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Khung thẻ trắng bo góc dùng chung cho các form (ví, ngân sách, mục tiêu, định kỳ,
/// chuyển tiền) — cùng kiểu viền/bo góc với thẻ lớn ở màn Thêm giao dịch.
///
/// Trước đây mỗi form tự vẽ [Container] riêng: có nơi bo góc 12 không viền, có nơi bo
/// góc 12 kèm viền — trông rời rạc và mỗi form một vẻ. Đặt các trường trong cùng một
/// [FormCard] rồi ngăn bằng [Divider] thay vì tách thành nhiều ô viền riêng.
class FormCard extends StatelessWidget {
  final List<Widget> children;

  const FormCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(children: children),
    );
  }
}

/// Dải phân cách giữa các dòng trong [FormCard], thụt lề để không chạm viền ngoài.
class FormDivider extends StatelessWidget {
  final double indent;

  const FormDivider({super.key, this.indent = 16});

  @override
  Widget build(BuildContext context) => Divider(height: 1, indent: indent, color: AppTheme.subtleColor);
}

/// Icon đặt trong khung vuông bo góc, nền là màu chính pha loãng — kiểu icon dùng cho
/// mọi hàng chọn (ví, danh mục, ngày...) ở màn Thêm giao dịch. Icon trần không có khung
/// trông phẳng và lạc lõng giữa các hàng có khung, nên mọi icon dẫn đầu một hàng chọn
/// trong form đều nên bọc bằng widget này thay vì đặt [Icon] thẳng.
class LeadingIconChip extends StatelessWidget {
  final IconData icon;
  /// Null = màu chủ đạo.
  final Color? color;
  final double size;

  const LeadingIconChip({
    super.key,
    required this.icon,
    this.color,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppTheme.primaryColor;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// Một hàng chọn giá trị trong [FormCard]: icon dẫn đầu, nhãn nhỏ phía trên giá trị,
/// chạm để mở picker — cùng kiểu với ô chọn ví/ngày ở màn Thêm giao dịch.
class FormFieldRow extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;

  /// Thay cho mũi tên mặc định ở cuối hàng, ví dụ số dư của ví hay nút xoá ngày hẹn.
  final Widget? trailing;

  const FormFieldRow({
    super.key,
    this.icon,
    this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (icon != null) ...[
              LeadingIconChip(icon: icon!, color: iconColor),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                (onTap != null
                    ? Icon(Icons.chevron_right, color: AppTheme.textSecondary)
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}


/// Một dòng gõ chữ trong [FormCard]: icon dẫn đầu + [TextField] không viền — cùng kiểu
/// với các dòng chọn khác trong cùng thẻ, thay vì để [TextField] trần không có icon.
class FormTextField extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final TextEditingController controller;
  final String? hintText;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool readOnly;
  final bool obscureText;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  /// Nút cuối dòng, ví dụ icon con mắt ẩn/hiện mật khẩu.
  final Widget? suffixIcon;

  const FormTextField({
    super.key,
    required this.icon,
    this.iconColor,
    required this.controller,
    this.hintText,
    this.maxLines = 1,
    this.keyboardType,
    this.readOnly = false,
    this.obscureText = false,
    this.onTap,
    this.onChanged,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: maxLines > 1 ? 10 : 0),
            child: LeadingIconChip(icon: icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: obscureText ? 1 : maxLines,
              obscureText: obscureText,
              keyboardType: keyboardType,
              readOnly: readOnly,
              onTap: onTap,
              onChanged: onChanged,
              style: TextStyle(fontSize: 15, color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(color: AppTheme.textSecondary),
                suffixIcon: suffixIcon,
                filled: false,
                // Theme chung của app đặt sẵn enabledBorder/focusedBorder (viền hộp bo
                // góc) cho mọi TextField — chỉ đặt `border` thôi không đè được hai
                // trường đó, nên chạm vào ô là tự nhiên nổi thêm một viền riêng chồng
                // lên khung của FormCard. Phải tắt từng trạng thái một.
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ô gõ chữ có nhãn nhỏ phía trên, đặt trong [FormCard] của riêng nó — cùng cách trình
/// bày với [AmountField] (nhãn xám nhỏ phía trên, nội dung đậm phía dưới), để ô tên
/// đứng một mình đầu form không bị nhẹ hều so với ô số tiền ngay bên dưới.
class FormLabeledTextField extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final ValueChanged<String>? onChanged;

  const FormLabeledTextField({
    super.key,
    required this.icon,
    this.iconColor,
    required this.label,
    required this.controller,
    this.hintText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          LeadingIconChip(icon: icon, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: AppTheme.textSecondary,
                    ),
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
