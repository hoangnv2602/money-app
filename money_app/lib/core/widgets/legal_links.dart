import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_constants.dart';
import '../utils/app_log.dart';

enum LegalDocument { terms, privacy }

bool get hasLegalPages => AppConstants.webUrl.isNotEmpty;

/// Hai trang này chỉ có tiếng Việt và tiếng Anh, và trình duyệt không biết ngôn ngữ chọn trong app.
Uri legalUri(LegalDocument document, String languageCode, {String webUrl = AppConstants.webUrl}) =>
    Uri.parse('$webUrl/${document.name}').replace(
      queryParameters: {'lang': languageCode == 'vi' ? 'vi' : 'en'},
    );

Future<void> openLegal(BuildContext context, LegalDocument document) async {
  final uri = legalUri(document, Localizations.localeOf(context).languageCode);
  try {
    if (!await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
      AppLog.error('Không mở được $uri');
    }
  } catch (e) {
    AppLog.error('Không mở được $uri: $e');
  }
}

/// Câu đồng ý ở màn đăng ký, kèm đường dẫn tới hai văn bản.
class RegisterAgreement extends StatelessWidget {
  const RegisterAgreement({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(
          l10n.registerAgreement,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: () => openLegal(context, LegalDocument.terms),
              child: Text(l10n.termsOfUse),
            ),
            TextButton(
              onPressed: () => openLegal(context, LegalDocument.privacy),
              child: Text(l10n.privacyPolicy),
            ),
          ],
        ),
      ],
    );
  }
}
