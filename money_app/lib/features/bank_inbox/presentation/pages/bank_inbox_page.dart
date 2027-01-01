import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../assistant/presentation/ai_access.dart';
import '../../../transaction/presentation/pages/add_transaction_page.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/entities/bank_item.dart';
import '../../domain/services/bank_inbox.dart';
import '../cubit/bank_inbox_cubit.dart';
import 'bank_link_page.dart';

/// Các khoản ngân hàng báo, chờ người dùng ghi vào sổ hoặc bỏ qua.
class BankInboxPage extends StatefulWidget {
  const BankInboxPage({super.key});

  @override
  State<BankInboxPage> createState() => _BankInboxPageState();
}

class _BankInboxPageState extends State<BankInboxPage> {
  final _cubit = sl<BankInboxCubit>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _cubit.load();
    // Quay lại từ màn cấp quyền của Android thì công tắc phải đổi theo ngay.
    _lifecycle = AppLifecycleListener(onResume: _cubit.load);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _record(BankItem item) async {
    final wallets = await sl<WalletRepository>().getWallets();
    if (!mounted) return;

    final wallet = BankInbox.walletFor(item, wallets);
    if (wallet == null) {
      await showMessage(context, AppLocalizations.of(context)!.bankNeedsWallet);
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(template: BankInbox.toDraft(item, wallet)),
    );
    if (saved == true) await _finish(item);
  }

  Future<void> _finish(BankItem item) async {
    try {
      await _cubit.markHandled(item);
    } catch (e) {
      if (mounted) await showMessage(context, AppException.from(e).message);
    }
  }

  Future<void> _toggleReading(bool on) async {
    final l10n = AppLocalizations.of(context)!;
    if (!on) {
      final losesItems = _cubit.state.items.any((i) => i.source == BankItemSource.notification);
      if (losesItems && !await _confirm(l10n.bankReadOffTitle, l10n.bankReadOffBody, l10n.turnOff)) return;
      return _cubit.stopReading();
    }

    if (!await _confirm(l10n.bankReadTitle, l10n.bankReadDisclosure, l10n.agree)) return;
    await _cubit.startReading();
    await _cubit.load();
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return accepted == true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.bankInbox),
        backgroundColor: AppTheme.cardColor,
      ),
      body: BlocBuilder<BankInboxCubit, BankInboxState>(
        bloc: _cubit,
        builder: (context, state) => RefreshIndicator(
          onRefresh: _cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _buildSources(l10n, state),
              const SizedBox(height: 16),
              if (state.error != null) ...[
                Text(state.error!, style: const TextStyle(color: AppTheme.errorColor)),
                const SizedBox(height: 12),
              ],
              if (state.isLoading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                  child: Text(
                    l10n.bankInboxEmpty,
                    textAlign: TextAlign.center,
                    style: TextStyle(height: 1.5, color: AppTheme.textSecondary),
                  ),
                )
              else
                for (final item in state.items)
                  _BankItemCard(
                    key: ValueKey(item.id),
                    item: item,
                    maybeRecorded: state.recordedIds.contains(item.id),
                    onRecord: () => _record(item),
                    onSkip: () => _finish(item),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSources(AppLocalizations l10n, BankInboxState state) => Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            if (state.canRead)
              SwitchListTile(
                value: state.isReading,
                onChanged: _toggleReading,
                secondary: Icon(Icons.notifications_active_outlined, color: AppTheme.primaryColor),
                title: Text(l10n.bankReadTitle),
                subtitle: Text(l10n.bankReadSubtitle),
              ),
            ListTile(
              leading: Icon(Icons.link, color: AppTheme.primaryColor),
              title: Text(l10n.bankLinks),
              subtitle: Text(l10n.bankLinksSubtitle),
              trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const BankLinkPage()),
                );
                if (mounted) await _cubit.load();
              },
            ),
          ],
        ),
      );
}

class _BankItemCard extends StatelessWidget {
  final BankItem item;
  final bool maybeRecorded;
  final VoidCallback onRecord;
  final VoidCallback onSkip;

  const _BankItemCard({
    super.key,
    required this.item,
    required this.maybeRecorded,
    required this.onRecord,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final secondary = TextStyle(fontSize: 13, color: AppTheme.textSecondary);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.bankName,
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppMoneyFormat.signed(item.amount, 'VND', positive: item.isIncome),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: item.isIncome ? AppTheme.successColor : AppTheme.errorColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${DateFormat.Hm().format(item.occurredAt)} · ${AppDateFormat.date(item.occurredAt)}',
            style: secondary,
          ),
          if (item.content.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(item.content, maxLines: 3, overflow: TextOverflow.ellipsis, style: secondary),
          ],
          if (maybeRecorded) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: AppTheme.warningColor),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.bankMaybeRecorded, style: secondary)),
              ],
            ),
          ],
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: onSkip, child: Text(l10n.skip)),
              TextButton(onPressed: onRecord, child: Text(l10n.bankRecord)),
            ],
          ),
        ],
      ),
    );
  }
}
