import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Thanh nút chính ghim ở đáy form.
class FormSaveBar extends StatelessWidget {
  final String label;

  /// Null = chưa bấm được.
  final VoidCallback? onPressed;
  final bool saving;

  /// Null = màu chủ đạo; thao tác không lấy lại được thì dùng màu cảnh báo.
  final Color? color;

  const FormSaveBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.saving = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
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
            ),
            child: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    label,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

  const FormErrorBox(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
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
