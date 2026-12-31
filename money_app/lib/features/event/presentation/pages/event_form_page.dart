import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../../domain/requests/create_event_request.dart';
import '../../domain/requests/update_event_request.dart';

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

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          widget.event == null ? l10n.eventNew : l10n.eventEdit,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                FormCard(children: [
                  FormLabeledTextField(
                    icon: Icons.luggage_outlined,
                    label: l10n.eventName,
                    controller: _name,
                    hintText: l10n.eventNameHint,
                    onChanged: (_) => setState(() {}),
                  ),
                ]),
                const SizedBox(height: 16),
                FormCard(children: [
                  FormFieldRow(
                    icon: Icons.event_outlined,
                    label: l10n.eventStart,
                    value: AppDateFormat.date(_start),
                    onTap: _pickStart,
                  ),
                  const FormDivider(),
                  FormFieldRow(
                    icon: Icons.event_available_outlined,
                    label: l10n.eventEnd,
                    value: _end == null ? l10n.eventNoEnd : AppDateFormat.date(_end!),
                    valueColor: _end == null ? AppTheme.textSecondary : null,
                    onTap: _pickEnd,
                    trailing: _end == null
                        ? null
                        : IconButton(
                            icon: Icon(Icons.close, color: AppTheme.textSecondary),
                            onPressed: () => setState(() => _end = null),
                          ),
                  ),
                  const FormDivider(),
                  FormFieldRow(
                    icon: Icons.account_balance_wallet,
                    label: l10n.eventWallet,
                    value: wallet?.name ?? l10n.eventAllWallets,
                    onTap: _wallets.isEmpty ? null : _pickWallet,
                    trailing: _walletId == null
                        ? null
                        : IconButton(
                            icon: Icon(Icons.close, color: AppTheme.textSecondary),
                            onPressed: () => setState(() => _walletId = null),
                          ),
                  ),
                ]),
                if (_error ?? (_reversed ? l10n.eventEndBeforeStart : null) case final error?)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(error, style: const TextStyle(color: AppTheme.errorColor)),
                  ),
              ],
            ),
          ),
          FormSaveBar(
            label: widget.event == null ? l10n.eventCreate : l10n.save,
            saving: _saving,
            onPressed: _canSave ? _save : null,
          ),
        ],
      ),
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
