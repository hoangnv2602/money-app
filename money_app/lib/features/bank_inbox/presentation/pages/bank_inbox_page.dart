import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../assistant/presentation/ai_access.dart';
import '../../../transaction/presentation/pages/add_transaction_page.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/entities/bank_item.dart';
import '../../domain/services/bank_inbox.dart';
import '../cubit/bank_inbox_cubit.dart';
import 'bank_link_page.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/soft_button.dart';
import '../../../../core/widgets/app_card.dart';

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
      showDragHandle: false,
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
          SoftButton(AppLocalizations.of(context)!.cancel, onPressed: () => Navigator.pop(dialogContext, false)),
          SoftButton(action, onPressed: () => Navigator.pop(dialogContext, true), tone: ButtonTone.primary),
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
                Text(state.error!, style: TextStyle(color: AppTheme.errorColor)),
                const SizedBox(height: 12),
              ],
              if (state.isLoading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.items.isEmpty)
                EmptyState(icon: AppIcon.bank, message: l10n.bankInboxEmpty)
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

  Widget _buildSources(AppLocalizations l10n, BankInboxState state) => FormCard(
        children: [
          if (state.canRead)
            FormSwitchRow(
              icon: AppIcon.bell,
              title: l10n.bankReadTitle,
              help: l10n.bankReadSubtitle,
              value: state.isReading,
              onChanged: _toggleReading,
            ),
          FormLinkRow(
            icon: AppIcon.link,
            title: l10n.bankLinks,
            help: l10n.bankLinksSubtitle,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const BankLinkPage()),
              );
              if (mounted) await _cubit.load();
            },
          ),
        ],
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

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
            spacing: 8,
            children: [
              SoftButton(l10n.skip, onPressed: onSkip),
              SoftButton(l10n.bankRecord, onPressed: onRecord, tone: ButtonTone.primary),
            ],
          ),
        ],
      ),
    );
  }
}
