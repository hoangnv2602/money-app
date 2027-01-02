import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../domain/repositories/wallet_share_repository.dart';
import '../../../../core/widgets/soft_button.dart';

/// Hỏi rồi rời một ví người khác chia sẻ. Trả về true khi đã rời.
///
/// Hộp thoại ở lại khi hỏng (việc này cần mạng) để lỗi hiện ngay chỗ vừa bấm.
Future<bool> confirmLeaveWallet(BuildContext context, Wallet wallet) async {
  final left = await showDialog<bool>(
    context: context,
    builder: (_) => _LeaveWalletDialog(wallet: wallet),
  );
  return left ?? false;
}

class _LeaveWalletDialog extends StatefulWidget {
  final Wallet wallet;

  const _LeaveWalletDialog({required this.wallet});

  @override
  State<_LeaveWalletDialog> createState() => _LeaveWalletDialogState();
}

class _LeaveWalletDialogState extends State<_LeaveWalletDialog> {
  bool _working = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wallet = widget.wallet;

    return AlertDialog(
      title: Text(l10n.leaveWallet),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.leaveWalletMessage(wallet.name, wallet.ownerName ?? '')),
          if (_error case final message?) ...[
            const SizedBox(height: 12),
            Text(message, style: TextStyle(color: AppTheme.errorColor)),
          ],
        ],
      ),
      actions: [
        SoftButton(l10n.cancel, onPressed: _working ? null : () => Navigator.pop(context, false)),
        SoftButton(l10n.leaveWallet, onPressed: _working ? null : _leave, tone: ButtonTone.danger),
      ],
    );
  }

  Future<void> _leave() async {
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      await sl<WalletShareRepository>().leave(widget.wallet.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _working = false;
        _error = AppException.from(e).message;
      });
    }
  }
}
