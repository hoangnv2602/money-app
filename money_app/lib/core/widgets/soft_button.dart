import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum ButtonTone {
  /// Việc chính: nền màu chủ đạo.
  primary,

  /// Huỷ, đóng, để sau: nền xám, chữ đậm.
  neutral,

  /// Xoá và những việc không lấy lại được: nền đỏ.
  danger,
}

/// Nút trong hộp thoại và nút phụ cạnh nút chính. Luôn có nền, vì nút chỉ có chữ thì khó nhận ra là bấm được.
class SoftButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonTone tone;

  const SoftButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.tone = ButtonTone.neutral,
  });

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      backgroundColor: switch (tone) {
        ButtonTone.primary => AppTheme.primaryColor,
        ButtonTone.neutral => AppTheme.trackColor,
        ButtonTone.danger => AppTheme.dangerButtonColor,
      },
      foregroundColor: tone == ButtonTone.neutral ? AppTheme.textPrimary : Colors.white,
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// "Xem tất cả", "Xem chi tiết" ở cuối dòng tiêu đề của một khối.
class SectionLink extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const SectionLink(this.label, {super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 13, fontWeight: FontWeight.w600),
    ),
    child: Text(label),
  );
}
