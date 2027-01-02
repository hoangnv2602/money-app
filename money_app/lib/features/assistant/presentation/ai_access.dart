import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import 'cubit/assistant_status_cubit.dart';
import '../../../core/widgets/soft_button.dart';

/// Gọi trước mọi lần gửi dữ liệu cho AI. Chỉ trả về true khi gói cho phép **và** người dùng đã đồng ý.
Future<bool> ensureAiAccess(BuildContext context) async {
  final status = await sl<AssistantStatusCubit>().load();
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context)!;

  if (!status.isAvailable) {
    await showMessage(context, l10n.aiUnavailable);
    return false;
  }
  if (!status.isPremium) {
    await showPremiumNeeded(context, l10n.aiNeedsPremium);
    return false;
  }
  return status.hasConsented || await askAiConsent(context);
}

Future<bool> askAiConsent(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.aiConsentTitle),
      content: SingleChildScrollView(child: Text(l10n.aiConsentBody)),
      actions: [
        SoftButton(l10n.cancel, onPressed: () => Navigator.pop(dialogContext, false)),
        SoftButton(l10n.agree, onPressed: () => Navigator.pop(dialogContext, true), tone: ButtonTone.primary),
      ],
    ),
  );
  if (accepted != true) return false;

  try {
    await sl<AssistantStatusCubit>().setConsent(true);
    return true;
  } catch (e) {
    if (context.mounted) await showMessage(context, AppException.from(e).message);
    return false;
  }
}

Future<void> showPremiumNeeded(BuildContext context, String message) async {
  final l10n = AppLocalizations.of(context)!;
  final open = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(message),
      actions: [
        SoftButton(l10n.close, onPressed: () => Navigator.pop(dialogContext, false)),
        SoftButton(l10n.viewPlans, onPressed: () => Navigator.pop(dialogContext, true), tone: ButtonTone.primary),
      ],
    ),
  );
  if (open == true && context.mounted) await context.push('/subscriptions');
}

Future<void> showMessage(BuildContext context, String message) => showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(message, style: TextStyle(color: AppTheme.textPrimary)),
        actions: [
          SoftButton(AppLocalizations.of(dialogContext)!.close, onPressed: () => Navigator.pop(dialogContext)),
        ],
      ),
    );
