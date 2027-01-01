import 'package:flutter/material.dart';

import '../../../../core/finance/debt_balance.dart';
import '../../../../core/finance/similar_person.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/person_avatar.dart';

/// Nhập hoặc chọn tên người vay/cho vay; trả về tên, rỗng nghĩa là bỏ tên.
///
/// Gợi ý những tên đã ghi: nợ gộp theo tên, mỗi lần gõ một kiểu là một người bị tách đôi.
class PersonPickerPage extends StatefulWidget {
  final String initialName;
  final List<String> names;

  const PersonPickerPage({super.key, required this.initialName, required this.names});

  @override
  State<PersonPickerPage> createState() => _PersonPickerPageState();
}

class _PersonPickerPageState extends State<PersonPickerPage> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close([String? name]) => Navigator.pop(context, (name ?? _controller.text).trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final keyword = DebtBalance.keyOf(_controller.text);
    // Đang mở lại tên cũ thì hiện đủ danh sách, không thì chỉ thấy đúng một tên đó.
    final showAll = keyword.isEmpty || _controller.text == widget.initialName;
    final similar = similarPerson(_controller.text, widget.names, language: l10n.localeName);
    final names = widget.names
        .where((n) => showAll || n == similar || DebtBalance.keyOf(n).contains(keyword))
        .toList();

    return PopScope(
      // Vuốt về cũng giữ tên vừa gõ, giống màn ghi chú.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: AppTheme.cardColor,
        appBar: AppBar(
          backgroundColor: AppTheme.cardColor,
          elevation: 0,
          title: Text(
            l10n.debtPerson,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
          actions: [TextButton(onPressed: _close, child: Text(l10n.keypadDone))],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                onSubmitted: _close,
                decoration: InputDecoration(
                  hintText: l10n.debtPersonHint,
                  counterText: '',
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final name in names)
                    ListTile(
                      leading: PersonAvatar(name: name),
                      title: Text(name, style: TextStyle(color: AppTheme.textPrimary)),
                      onTap: () => _close(name),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
