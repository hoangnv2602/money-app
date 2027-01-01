import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../assistant/presentation/ai_access.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/entities/bank_link.dart';
import '../cubit/bank_link_cubit.dart';

/// Nối ví với tài khoản ngân hàng qua SePay. App không bao giờ hỏi mật khẩu ngân hàng.
class BankLinkPage extends StatefulWidget {
  const BankLinkPage({super.key});

  @override
  State<BankLinkPage> createState() => _BankLinkPageState();
}

class _BankLinkPageState extends State<BankLinkPage> {
  final _cubit = sl<BankLinkCubit>()..load();
  bool _busy = false;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      final error = AppException.from(e);
      if (mounted) {
        error.code == AppException.planLimitCode
            ? await showPremiumNeeded(context, error.message)
            : await showMessage(context, error.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add(List<BankLink> links) async {
    final l10n = AppLocalizations.of(context)!;
    final wallets = (await sl<WalletRepository>().getWallets())
        .where((w) =>
            w.isActive &&
            !w.isShared &&
            w.currency == 'VND' &&
            links.every((link) => link.walletId != w.id))
        .toList();
    if (!mounted) return;
    if (wallets.isEmpty) return showMessage(context, l10n.bankNeedsVndWallet);

    final wallet =
        await showWalletPicker(context: context, wallets: wallets, title: l10n.bankLinkPickWallet);
    if (wallet != null && mounted) await _connect(wallet.id);
  }

  Future<void> _connect(String walletId) => _run(() async {
        final link = await _cubit.connect(walletId);
        if (!mounted) return;
        await Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => _BankLinkGuidePage(link)),
        );
      });

  Future<bool> _confirm(String message, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppLocalizations.of(dialogContext)!.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(action, style: const TextStyle(color: AppTheme.errorColor)),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(title: Text(l10n.bankLinks), backgroundColor: AppTheme.cardColor),
      body: BlocBuilder<BankLinkCubit, BankLinkState>(
        bloc: _cubit,
        builder: (context, state) => switch (state) {
          BankLinkLoading() => const Center(child: CircularProgressIndicator()),
          BankLinkError(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: _cubit.load, child: Text(l10n.retry)),
                ],
              ),
            ),
          BankLinkLoaded(:final links) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.bankLinkIntro,
                  style: TextStyle(fontSize: 14, height: 1.5, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                for (final link in links) _buildLink(l10n, link),
                const SizedBox(height: 4),
                FilledButton.icon(
                  onPressed: _busy ? null : () => _add(links),
                  icon: const Icon(Icons.add_link),
                  label: Text(l10n.bankLinkAdd),
                ),
              ],
            ),
        },
      ),
    );
  }

  Widget _buildLink(AppLocalizations l10n, BankLink link) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.account_balance_outlined, color: AppTheme.primaryColor),
                title: Text(link.walletName),
                subtitle: Text(
                  link.lastReceivedAt == null
                      ? l10n.bankLinkWaiting
                      : l10n.bankLinkLast(AppDateFormat.date(link.lastReceivedAt!)),
                ),
              ),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            if (await _confirm(l10n.bankLinkNewKeyConfirm, l10n.bankLinkNewKey) &&
                                mounted) {
                              await _connect(link.walletId);
                            }
                          },
                    child: Text(l10n.bankLinkNewKey),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            if (await _confirm(l10n.bankLinkRemoveConfirm, l10n.bankLinkRemove)) {
                              await _run(() => _cubit.disconnect(link.walletId));
                            }
                          },
                    child: Text(
                      l10n.bankLinkRemove,
                      style: const TextStyle(color: AppTheme.errorColor),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}

/// Các bước làm bên SePay. Khoá chỉ hiện ở đây một lần.
class _BankLinkGuidePage extends StatelessWidget {
  final BankLink link;

  const _BankLinkGuidePage(this.link);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [
      l10n.bankLinkStep1,
      l10n.bankLinkStep2,
      l10n.bankLinkStep3,
      l10n.bankLinkStep4,
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(title: Text(link.walletName), backgroundColor: AppTheme.cardColor),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (index, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${index + 1}. $step',
                style: TextStyle(fontSize: 15, height: 1.5, color: AppTheme.textPrimary),
              ),
            ),
          _CopyField(
            label: l10n.bankLinkUrl,
            value: '${sl<ApiService>().baseUrl}/bank-links/sepay',
          ),
          const SizedBox(height: 12),
          _CopyField(label: l10n.bankLinkKey, value: link.key ?? ''),
          const SizedBox(height: 12),
          Text(
            l10n.bankLinkKeyOnce,
            style: const TextStyle(fontSize: 13, height: 1.5, color: AppTheme.warningColor),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(l10n.done)),
        ],
      ),
    );
  }
}

class _CopyField extends StatefulWidget {
  final String label;
  final String value;

  const _CopyField({required this.label, required this.value});

  @override
  State<_CopyField> createState() => _CopyFieldState();
}

class _CopyFieldState extends State<_CopyField> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) => Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          title: Text(
            widget.label,
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          subtitle: Text(
            widget.value,
            style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
          ),
          trailing: Icon(
            _copied ? Icons.check : Icons.copy,
            size: 18,
            color: _copied ? AppTheme.successColor : AppTheme.textSecondary,
          ),
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: widget.value));
            if (mounted) setState(() => _copied = true);
          },
        ),
      );
}
