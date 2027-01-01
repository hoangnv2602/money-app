import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Thanh nút chính ghim ở đáy form.
class FormSaveBar extends StatelessWidget {
  final String label;

  /// Dòng nhỏ dưới nhãn, nói còn thiếu gì.
  final String? note;

  /// Null = chưa bấm được.
  final VoidCallback? onPressed;
  final bool saving;

  /// Null = màu chủ đạo; thao tác không lấy lại được thì dùng màu cảnh báo.
  final Color? color;

  const FormSaveBar({
    super.key,
    required this.label,
    this.note,
    required this.onPressed,
    this.saving = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.bottomBarDecoration,
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: saving ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: color ?? AppTheme.primaryColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppTheme.textSecondary.withValues(alpha: 0.1),
              disabledForegroundColor: AppTheme.textSecondary,
              elevation: 0,
              // Lề dọc mặc định không chừa đủ chỗ cho hai dòng chữ.
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
            child: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        if (note != null) Text(note!, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Lỗi hiện ngay trong form, cho những thao tác mà người dùng phải biết vì sao hỏng.
class FormErrorBox extends StatelessWidget {
  final String message;
  final EdgeInsetsGeometry margin;

  const FormErrorBox(
    this.message, {
    super.key,
    this.margin = const EdgeInsets.only(top: 12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: const TextStyle(fontSize: 13, color: AppTheme.errorColor),
      ),
    );
  }
}
