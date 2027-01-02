import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Giải đáp những chỗ người dùng hay hiểu nhầm số liệu. Đọc được cả khi mất mạng.
class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final faq = [
      (l10n.faqCurrencyQ, l10n.faqCurrencyA),
      (l10n.faqFutureQ, l10n.faqFutureA),
      (l10n.faqAllowanceQ, l10n.faqAllowanceA),
      (l10n.faqOfflineQ, l10n.faqOfflineA),
      (l10n.faqCategoryQ, l10n.faqCategoryA),
      (l10n.faqDeviceQ, l10n.faqDeviceA),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.support)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Material(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (question, answer) in faq)
                  ExpansionTile(
                    shape: const Border(),
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    title: Text(
                      question,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    expandedAlignment: AlignmentDirectional.centerStart,
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      Text(
                        answer,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (AppConstants.supportEmail.isNotEmpty) ...[
            const SizedBox(height: 16),
            Material(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const AppIconTile(AppIcon.mail, size: 40),
                title: Text(l10n.contactUs),
                subtitle: const Text(AppConstants.supportEmail),
                trailing: Icon(Icons.copy, size: 18, color: AppTheme.textSecondary),
                onTap: () => Clipboard.setData(
                  const ClipboardData(text: AppConstants.supportEmail),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
