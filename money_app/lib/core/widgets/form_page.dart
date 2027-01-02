import 'package:flutter/material.dart';

import '../../features/transaction/presentation/widgets/amount_keypad.dart';
import '../../l10n/app_localizations.dart';
import '../errors/app_exception.dart';
import '../theme/app_theme.dart';
import 'form_save_bar.dart';
import 'plan_limit_box.dart';
import 'soft_button.dart';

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

  /// Câu nói gói đang dùng không cho tạo. Có thì hiện thay cho [error].
  final String? planLimit;

  /// Bàn phím số của ô tiền đang mở.
  final Widget? keypad;

  /// Có thì hiện nút xoá ở góc, chỉ dùng khi đang sửa.
  final FormDelete? delete;

  const FormPage({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.saveLabel,
    this.saveNote,
    this.saving = false,
    this.error,
    this.planLimit,
    this.keypad,
    this.delete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FormAppBar(title, delete: saving ? null : delete),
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
          if (planLimit case final message?)
            PlanLimitBox(message, margin: const EdgeInsets.fromLTRB(16, 0, 16, 12))
          else if (error case final error?)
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
  final FormDelete? delete;

  const FormAppBar(this.title, {super.key, this.delete});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    automaticallyImplyLeading: false,
    leadingWidth: 100,
    leading: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: TextButton(
          // maybePop để form có PopScope kịp hỏi trước khi bỏ dữ liệu đang gõ.
          onPressed: () => Navigator.maybePop(context),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.textPrimary,
            backgroundColor: AppTheme.trackColor,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            minimumSize: const Size(56, 40),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
        ),
      ),
    ),
    title: Text(title),
    actions: [if (delete case final delete?) _DeleteButton(delete)],
  );
}

/// Việc xoá bản ghi đang mở trong form.
class FormDelete {
  final String title;
  final String message;
  final Future<void> Function() run;

  /// Nhận câu báo lỗi khi xoá hỏng, form hiện nó ở chỗ của lỗi lưu.
  final ValueChanged<String> onError;

  const FormDelete({
    required this.title,
    required this.message,
    required this.run,
    required this.onError,
  });
}

class _DeleteButton extends StatefulWidget {
  final FormDelete delete;

  const _DeleteButton(this.delete);

  @override
  State<_DeleteButton> createState() => _DeleteButtonState();
}

class _DeleteButtonState extends State<_DeleteButton> {
  bool _busy = false;

  Future<void> _onPressed() async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.delete.title),
        content: Text(widget.delete.message),
        actions: [
          SoftButton(l10n.cancel, onPressed: () => Navigator.pop(ctx, false)),
          SoftButton(
            l10n.delete,
            onPressed: () => Navigator.pop(ctx, true),
            tone: ButtonTone.danger,
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.delete.run();
      if (mounted) navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      widget.delete.onError(AppException.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(Icons.delete_outline, color: AppTheme.errorColor),
    tooltip: AppLocalizations.of(context)!.delete,
    onPressed: _busy ? null : _onPressed,
  );
}
