import 'package:flutter/material.dart';

import '../../../../core/widgets/app_logo.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/legal_links.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/category_icon_set.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutUs)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),
          const Center(child: AppLogo()),
          const SizedBox(height: 12),
          Text(
            AppConstants.appName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            l10n.appVersion(AppConstants.appVersion),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.aboutDescription,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.5, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          FormCard(
            children: [
              if (hasLegalPages) ...[
                FormLinkRow(
                  icon: AppIcon.document,
                  title: l10n.termsOfUse,
                  onTap: () => openLegal(context, LegalDocument.terms),
                ),
                FormLinkRow(
                  icon: AppIcon.privacy,
                  title: l10n.privacyPolicy,
                  onTap: () => openLegal(context, LegalDocument.privacy),
                ),
              ],
              FormLinkRow(
                icon: AppIcon.document,
                title: l10n.openSourceLicenses,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppConstants.appName,
                  applicationVersion: AppConstants.appVersion,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
