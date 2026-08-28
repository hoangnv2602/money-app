import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Mở màn nhập ghi chú; trả về nội dung đã nhập.
///
/// Không trả null: quay lại là lưu, đúng như thiết kế — màn này không có nút Lưu, và
/// bắt người dùng bấm thêm một nút nữa chỉ để giữ vài chữ vừa gõ là thừa.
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
            onPressed: () => Navigator.pop(context, _controller.text),
          ),
          title: Text(
            widget.title ?? l10n.note,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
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
            style: const TextStyle(fontSize: 17, color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: widget.hint ?? l10n.enterNote,
              hintStyle: const TextStyle(fontSize: 17, color: AppTheme.textSecondary),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ),
    );
  }
}
