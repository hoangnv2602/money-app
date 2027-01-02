import 'package:flutter/material.dart';

import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_page.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../../domain/requests/create_event_request.dart';
import '../../domain/requests/update_event_request.dart';
import '../../../../core/utils/category_icon_set.dart';

/// Tạo/sửa sự kiện. Đóng kèm sự kiện vừa lưu.
class EventFormPage extends StatefulWidget {
  final Event? event;

  const EventFormPage({super.key, this.event});

  @override
  State<EventFormPage> createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  static const _maxName = 100;

  late final _name = TextEditingController(text: widget.event?.name);
  late DateTime _start = widget.event?.startDate ?? DateUtils.dateOnly(DateTime.now());
  late DateTime? _end = widget.event?.endDate;
  late String? _walletId = widget.event?.walletId;

  List<Wallet> _wallets = const [];
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWallets();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _loadWallets() async {
    try {
      final wallets = await sl<WalletRepository>().getWallets();
      if (mounted) {
        setState(() => _wallets = wallets
            .where((w) => !w.isShared && (w.isActive || w.id == _walletId))
            .toList());
      }
    } catch (_) {
      // Không có danh sách ví thì vẫn tạo được sự kiện cho mọi ví.
    }
  }

  bool get _canSave {
    final length = _name.text.trim().length;
    return length > 0 && length <= _maxName && !_reversed;
  }

  bool get _reversed => _end != null && _end!.isBefore(_start);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wallet = _wallets.where((w) => w.id == _walletId).firstOrNull;

    return FormPage(
      title: widget.event == null ? l10n.eventNew : l10n.eventEdit,
      saving: _saving,
      error: _error ?? (_reversed ? l10n.eventEndBeforeStart : null),
      onSave: _canSave ? _save : null,
      children: [
        FormCard(children: [
          FormTextField(
            icon: AppIcon.event,
            label: l10n.eventName,
            controller: _name,
            hintText: l10n.eventNameHint,
            onChanged: (_) => setState(() {}),
          ),
        ]),
        FormCard(children: [
          FormDateRow(
            label: l10n.eventStart,
            date: _start,
            onTap: _pickStart,
            onChanged: (date) => setState(() => _start = date),
          ),
          const FormDivider(),
          FormFieldRow(
            icon: AppIcon.calendar,
            label: l10n.eventEnd,
            value: _end == null ? l10n.eventNoEnd : AppDateFormat.date(_end!),
            isEmpty: _end == null,
            onTap: _pickEnd,
            onClear: () => setState(() => _end = null),
          ),
          const FormDivider(),
          FormFieldRow(
            icon: AppIcon.wallet,
            leading: wallet == null ? null : WalletIconTile(wallet),
            label: l10n.eventWallet,
            value: wallet?.name ?? l10n.eventAllWallets,
            onTap: _wallets.isEmpty ? null : _pickWallet,
            onClear: _walletId == null ? null : () => setState(() => _walletId = null),
          ),
          if (_walletId != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(68, 0, 16, 12),
              child: Text(
                l10n.walletEventsShared,
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ),
        ]),
      ],
    );
  }

  Future<void> _pickStart() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _start = DateUtils.dateOnly(picked));
  }

  Future<void> _pickEnd() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _end == null || _reversed ? _start : _end!,
      firstDate: _start,
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _end = DateUtils.dateOnly(picked));
  }

  Future<void> _pickWallet() async {
    final picked = await showWalletPicker(
      context: context,
      wallets: _wallets,
      selected: _wallets.where((w) => w.id == _walletId).firstOrNull,
    );
    if (picked != null && mounted) setState(() => _walletId = picked.id);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final repository = sl<EventRepository>();
      final name = _name.text.trim();
      final saved = widget.event == null
          ? await repository.createEvent(CreateEventRequest(
              name: name, startDate: _start, endDate: _end, walletId: _walletId))
          : await repository.updateEvent(
              widget.event!.id,
              UpdateEventRequest(
                  name: name, startDate: _start, endDate: _end, walletId: _walletId));
      if (mounted) Navigator.pop(context, saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppException.from(e).message;
      });
    }
  }
}
