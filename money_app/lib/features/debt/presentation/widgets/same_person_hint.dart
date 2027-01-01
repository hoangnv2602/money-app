import 'package:flutter/material.dart';

import '../../../../core/finance/similar_person.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

/// "Анне" trong khi sổ nợ đã có "Анна": mời dùng tên cũ. Không tự đổi, vì có thể là hai người thật.
class SamePersonHint extends StatelessWidget {
  final String person;
  final Iterable<String> names;
  final ValueChanged<String> onPick;

  const SamePersonHint({super.key, required this.person, required this.names, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = similarPerson(person, names, language: l10n.localeName);
    if (name == null) return const SizedBox.shrink();

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 60, end: 8, bottom: 4),
        child: TextButton(
          onPressed: () => onPick(name),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(l10n.debtSamePerson(name), textAlign: TextAlign.start),
        ),
      ),
    );
  }
}
