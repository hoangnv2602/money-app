import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';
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

/// Câu đồng ý ở màn đăng ký, chạm vào tên văn bản trong câu để mở.
///
/// Câu dịch đánh dấu hai tên bằng `[ ]`, điều khoản trước, chính sách sau: nhiều thứ tiếng chia đuôi từ
/// trong câu nên không tìm theo tên văn bản được.
class RegisterAgreement extends StatefulWidget {
  const RegisterAgreement({super.key});

  @override
  State<RegisterAgreement> createState() => _RegisterAgreementState();
}

class _RegisterAgreementState extends State<RegisterAgreement> {
  late final _links = [
    for (final document in LegalDocument.values)
      TapGestureRecognizer()..onTap = () => openLegal(context, document),
  ];

  @override
  void dispose() {
    for (final link in _links) {
      link.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = AppLocalizations.of(context)!.registerAgreement.split(RegExp(r'[\[\]]'));
    return Text.rich(
      TextSpan(children: [
        for (final (i, part) in parts.indexed)
          i.isEven
              ? TextSpan(text: part)
              : TextSpan(
                  text: part,
                  recognizer: _links[i ~/ 2],
                  style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
                ),
      ]),
      textAlign: TextAlign.center,
      // Dòng cao để hai đường dẫn dễ chạm.
      style: TextStyle(fontSize: 13, height: 1.8, color: AppTheme.textSecondary),
    );
  }
}
