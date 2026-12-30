import '../../../l10n/app_localizations.dart';
import '../data/biometric_auth.dart';

/// Câu chữ của hộp hỏi vân tay/khuôn mặt, dùng chung cho lúc bật và lúc mở khoá.
Future<bool> Function(BiometricAuth) biometricPrompt(AppLocalizations l10n) =>
    (auth) =>
        auth.authenticate(title: l10n.appLock, reason: l10n.biometricReason, cancel: l10n.cancel);
