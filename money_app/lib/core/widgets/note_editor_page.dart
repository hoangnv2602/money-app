import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Mở màn nhập ghi chú; trả về nội dung đã nhập.
///
/// Không trả null: dấu tích và nút quay lại đều lưu. Dấu tích để người dùng biết bấm vào đâu khi
/// viết xong, còn quay lại vẫn lưu để không ai mất chữ vừa gõ.
Future<String?> showNoteEditor(
  BuildContext context, {
  required String initialText,
  String? title,
  String? hint,
}) {
  return Navigator.push<String>(
    context,
    MaterialPageRoute(
      builder: (_) => NoteEditorPage(
        initialText: initialText,
        title: title,
        hint: hint,
      ),
    ),
  );
}

/// Màn nhập ghi chú, chiếm hết màn hình.
///
/// Là một trang riêng chứ không phải hộp trượt: ghi chú có thể dài vài dòng, và bàn
/// phím chiếm gần nửa màn hình nên hộp trượt chỉ còn lại một khe hẹp để gõ.
class NoteEditorPage extends StatefulWidget {
  final String initialText;
  final String? title;
  final String? hint;

  const NoteEditorPage({
    super.key,
    required this.initialText,
    this.title,
    this.hint,
  });

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      // Chặn pop mặc định để tự trả nội dung về. Vuốt cạnh màn hình để quay lại cũng
      // phải lưu, không thì người dùng gõ xong vuốt về là mất trắng.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _controller.text);
      },
      child: Scaffold(
        backgroundColor: AppTheme.cardColor,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppTheme.textPrimary),
            onPressed: () => Navigator.pop(context, _controller.text),
          ),
          title: Text(widget.title ?? l10n.note),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: IconButton.filled(
                icon: const Icon(Icons.check, size: 22),
                tooltip: l10n.done,
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  fixedSize: const Size.square(40),
                ),
                onPressed: () => Navigator.pop(context, _controller.text),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            // Cao hết phần còn lại: chạm chỗ nào cũng vào được ô nhập, không phải nhắm
            // đúng một dòng chữ.
            expands: true,
            maxLines: null,
            textAlignVertical: TextAlignVertical.top,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(fontSize: 16, color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: widget.hint ?? l10n.enterNote,
              hintStyle: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
    );
  }
}
