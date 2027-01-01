import 'package:flutter/material.dart';

import '../../features/transaction/presentation/widgets/amount_keypad.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'form_save_bar.dart';

/// Khung của mọi form tạo/sửa: "Huỷ" ở góc, tiêu đề ở giữa, các thẻ cách đều nhau, nút lưu ghim ở
/// đáy và bàn phím số trồi lên bên dưới nút đó.
class FormPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  /// Null = "Lưu". Chỉ đổi khi nút làm việc khác hẳn việc lưu, ví dụ "Chuyển tiền".
  final String? saveLabel;

  /// Null = chưa bấm được.
  final VoidCallback? onSave;

  /// Dòng nhỏ dưới nhãn nút, nói còn thiếu gì.
  final String? saveNote;
  final bool saving;

  /// Lỗi của lần lưu vừa rồi. Ghim ngay trên nút lưu để form dài cũng không bị khuất.
  final String? error;

  /// Bàn phím số của ô tiền đang mở.
  final Widget? keypad;

  const FormPage({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.saveLabel,
    this.saveNote,
    this.saving = false,
    this.error,
    this.keypad,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FormAppBar(title),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: children,
              ),
            ),
          ),
          if (error case final error?)
            FormErrorBox(error, margin: const EdgeInsets.fromLTRB(16, 0, 16, 12)),
          if (keypad == null || !AmountKeypad.coversSaveBar(context))
            FormSaveBar(
              label: saveLabel ?? AppLocalizations.of(context)!.save,
              note: saveNote,
              saving: saving,
              onPressed: onSave,
            ),
          ?keypad,
        ],
      ),
    );
  }
}

/// Thanh tiêu đề của form và của bước chọn đứng trước form.
class FormAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const FormAppBar(this.title, {super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
      automaticallyImplyLeading: false,
      leadingWidth: 92,
      leading: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          // maybePop để form có PopScope kịp hỏi trước khi bỏ dữ liệu đang gõ.
          onPressed: () => Navigator.maybePop(context),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.textSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            textStyle: const TextStyle(fontSize: 15),
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(AppLocalizations.of(context)!.cancel)),
        ),
      ),
      title: Text(title),
    );
}
