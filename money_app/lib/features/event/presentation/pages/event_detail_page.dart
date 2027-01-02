import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../../transaction/presentation/pages/transaction_detail_page.dart';
import '../../../transaction/presentation/widgets/transaction_day_card.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../cubit/event_cubit.dart';
import '../cubit/travel_mode_cubit.dart';
import '../widgets/event_labels.dart';
import '../widgets/event_totals_view.dart';
import 'event_form_page.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/widgets/soft_button.dart';
import '../../../../core/widgets/app_card.dart';

class EventDetailPage extends StatefulWidget {
  final Event event;

  const EventDetailPage({super.key, required this.event});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  final _finance = sl<FinanceService>();
  final _travelMode = sl<TravelModeCubit>();
  late final StreamSubscription<void> _changes;

  late Event _event = widget.event;
  List<Transaction>? _transactions;
  Map<String, String> _currencies = const {};

  /// Ví của sự kiện; null khi sự kiện tính cho mọi ví.
  Wallet? _wallet;
  EventTotals _totals = const {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _changes = _finance.watchChanges().listen((_) => _load());
  }

  @override
  void dispose() {
    _changes.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final wallet = _event.walletId == null
          ? null
          : (await sl<WalletRepository>().getWallets())
              .where((w) => w.id == _event.walletId)
              .firstOrNull;
      final currencies = _event.isShared
          ? {if (wallet != null) wallet.id: wallet.currency}
          : await _finance.ownWalletCurrencies();
      // Xem gộp thì không có khoản của ví người khác chia sẻ.
      final all = await sl<TransactionRepository>()
          .getTransactions(walletId: _event.isShared ? _event.walletId : null);
      final totals = await EventCubit.totalsOf(_finance, [_event]);
      if (!mounted) return;

      setState(() {
        _error = null;
        _wallet = wallet;
        _currencies = currencies;
        _totals = totals[_event.id] ?? const {};
        _transactions = all
            .where((t) => t.eventId == _event.id && currencies.containsKey(t.walletId))
            .toList()
          ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
      });
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    }
  }

  Future<void> _edit() async {
    final saved = await showFullScreenSheet<Event>(
      context: context,
      builder: (_) => EventFormPage(event: _event),
    );
    if (saved == null || !mounted) return;

    setState(() => _event = saved);
    // Vừa đặt ngày kết thúc về trước hôm nay thì chế độ du lịch phải tắt theo.
    await _travelMode.activeEvent();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.eventDeleteTitle),
        content: Text(l10n.eventDeleteMessage(_event.name)),
        actions: [
          SoftButton(l10n.cancel, onPressed: () => Navigator.pop(ctx, false)),
          SoftButton(l10n.delete, onPressed: () => Navigator.pop(ctx, true), tone: ButtonTone.danger),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await sl<EventRepository>().deleteEvent(_event.id);
      if (_travelMode.state == _event.id) await _travelMode.stop();
      if (mounted) navigator.pop();
    } catch (e) {
      final message = AppException.from(e).message;
      AppLog.error('Không xoá được sự kiện: $message');
      if (mounted) setState(() => _error = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(_event.name),
        actions: _event.isShared ? null : [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: AppTheme.textSecondary),
            tooltip: l10n.eventEdit,
            onPressed: _edit,
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: AppTheme.errorColor),
            tooltip: l10n.eventDeleteTitle,
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  [
                    eventDates(l10n, _event),
                    ?eventOwner(l10n, _event),
                    ?_wallet?.name,
                  ].join(' • '),
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 8),
                EventTotalsView(totals: _totals, fontSize: 18),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!_event.isFinished(DateTime.now()) && (_wallet?.canWrite ?? !_event.isShared)) ...[
            _buildTravelMode(l10n),
            const SizedBox(height: 16),
          ],
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(error, style: TextStyle(color: AppTheme.errorColor)),
            ),
          ..._buildTransactions(l10n),
        ],
      ),
    );
  }

  Widget _buildTravelMode(AppLocalizations l10n) => FormCard(children: [
        BlocBuilder<TravelModeCubit, String?>(
          bloc: _travelMode,
          builder: (context, active) => SwitchListTile(
            value: active == _event.id,
            onChanged: (on) => on ? _travelMode.start(_event.id) : _travelMode.stop(),
            secondary: const AppIconTile(AppIcon.flight),
            title: Text(
              l10n.travelMode,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            subtitle: Text(
              l10n.travelModeHelp,
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ),
        ),
      ]);

  List<Widget> _buildTransactions(AppLocalizations l10n) {
    final transactions = _transactions;
    if (transactions == null) {
      return [if (_error == null) const Center(child: CircularProgressIndicator())];
    }
    if (transactions.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            l10n.eventNoTransactions,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      ];
    }

    return [
      FormCard(children: [
        for (final (index, transaction) in transactions.indexed) ...[
          if (index > 0) const FormDivider(),
          _buildRow(l10n, transaction),
        ],
      ]),
    ];
  }

  Widget _buildRow(AppLocalizations l10n, Transaction transaction) => InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => TransactionDetailPage(transaction: transaction, onChanged: _load),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        AppDateFormat.date(transaction.transactionDate),
                        if (transaction.transactionDate.isAfter(DateTime.now()))
                          l10n.debtNotCountedYet,
                        ?recorderLabel(l10n, transaction),
                        ?transaction.subtitle,
                      ].join(' • '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              MoneyText(
                AppMoneyFormat.signed(
                  transaction.amount,
                  _currencies[transaction.walletId] ?? '',
                  positive: !transaction.type.isOutgoing,
                ),
                maxShare: 0.45,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: transaction.type.isOutgoing ? AppTheme.errorColor : AppTheme.successColor,
                ),
              ),
            ],
          ),
        ),
      );
}
