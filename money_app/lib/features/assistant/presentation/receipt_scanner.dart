import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../core/errors/app_exception.dart';
import '../../../l10n/app_localizations.dart';
import '../../transaction/domain/entities/transaction.dart';
import '../../transaction/presentation/widgets/photo_widgets.dart';
import '../../wallet/domain/repositories/wallet_repository.dart';
import '../domain/entities/receipt.dart';
import '../domain/repositories/assistant_repository.dart';
import 'ai_access.dart';

/// Chụp hoá đơn rồi đọc thành khoản chi điền sẵn, kèm chính tấm ảnh đó. Null = người dùng thôi hoặc
/// không đọc được (đã báo lý do).
Future<({Transaction draft, Uint8List photo})?> scanReceipt(BuildContext context) async {
  if (!await ensureAiAccess(context) || !context.mounted) return null;

  final photo = (await pickPhotos(context, limit: 1)).firstOrNull;
  if (photo == null || !context.mounted) return null;

  final l10n = AppLocalizations.of(context)!;
  if (photo.length > AssistantRepository.maxReceiptBytes) {
    await showMessage(
      context,
      l10n.photoUnsupported(AssistantRepository.maxReceiptBytes ~/ (1024 * 1024)),
    );
    return null;
  }

  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.readingReceipt)),
          ],
        ),
      ),
    ),
  );

  Receipt? receipt;
  String? error;
  try {
    receipt = await sl<AssistantRepository>().readReceipt(photo);
  } catch (e) {
    error = AppException.from(e).message;
  }
  navigator.pop();
  if (!context.mounted) return null;

  if (receipt == null) {
    await showMessage(context, error!);
    return null;
  }

  final wallets = await sl<WalletRepository>().getWallets();
  if (!context.mounted) return null;

  final amount = receipt.amount;
  if (amount == null) {
    await showMessage(context, l10n.receiptNoAmount);
  } else if (receipt.walletFrom(wallets) == null) {
    await showMessage(context, l10n.receiptCurrencyMismatch(receipt.currency ?? ''));
  }
  return (draft: receipt.toDraft(wallets, DateTime.now()), photo: photo);
}
