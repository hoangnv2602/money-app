import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../event/domain/repositories/event_repository.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/requests/create_transaction_request.dart';

sealed class DuplicateResult {}

class DuplicateSaved extends DuplicateResult {
  final Transaction transaction;
  DuplicateSaved(this.transaction);
}

/// Người dùng muốn mở form đầy đủ để sửa trước.
class DuplicateEdit extends DuplicateResult {}

/// Chọn ngày rồi ghi thêm một khoản giống hệt [source].
Future<DuplicateResult?> showDuplicateSheet(
  BuildContext context, {
  required Transaction source,
  required String currency,
}) =>
    showModalBottomSheet<DuplicateResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _DuplicateSheet(source: source, currency: currency),
    );

/// Giờ của bản sao: hôm nay thì lấy lúc này. Giữ giờ cũ mà giờ đó chưa tới thì khoản vừa ghi
/// thành giao dịch tương lai và không được tính vào đã chi.
DateTime duplicateDate(DateTime day, DateTime source, DateTime now) =>
    DateUtils.isSameDay(day, now)
        ? now
        : DateTime(day.year, day.month, day.day, source.hour, source.minute, source.second);

class _DuplicateSheet extends StatefulWidget {
  final Transaction source;
  final String currency;

  const _DuplicateSheet({required this.source, required this.currency});

  @override
  State<_DuplicateSheet> createState() => _DuplicateSheetState();
}

class _DuplicateSheetState extends State<_DuplicateSheet> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;
  String? _error;

  Future<void> _pickDay() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _day = DateUtils.dateOnly(picked));
  }

  void _step(int days) => setState(() => _day = DateUtils.addDaysToDate(_day, days));

  /// Sao chép một khoản của chuyến đi đã xong sang hôm nay thì không còn là của chuyến đi đó.
  Future<String?> _eventIdOn(DateTime date) async {
    final id = widget.source.eventId;
    if (id == null) return null;

    final events = await sl<EventRepository>().getLocalEvents();
    final event = events.where((e) => e.id == id).firstOrNull;
    final usable = event != null &&
        !DateUtils.dateOnly(date).isBefore(event.startDate) &&
        !event.isFinished(date);
    return usable ? id : null;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    final source = widget.source;
    final date = duplicateDate(_day, source.transactionDate, DateTime.now());
    try {
      final created = await sl<TransactionRepository>().createTransaction(
        CreateTransactionRequest(
          walletId: source.walletId,
          categoryId: source.categoryId,
          description: source.description,
          amount: source.amount,
          transactionType: source.type.value,
          transactionDate: date,
          note: source.note,
          counterparty: source.counterparty,
          excludeFromReport: source.excludeFromReport,
          eventId: await _eventIdOn(date),
        ),
      );
      if (mounted) Navigator.pop(context, DuplicateSaved(created));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppException.from(e).message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final source = widget.source;
    final language = Localizations.localeOf(context).languageCode;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.duplicateTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                FormCard(
                  children: [
                    FormFieldRow(
                      icon: Icons.receipt_long_outlined,
                      label: [source.title, ?source.walletName].join(' • '),
                      value: AppMoneyFormat.signed(
                        source.amount,
                        widget.currency,
                        positive: !source.type.isOutgoing,
                      ),
                      trailing: const SizedBox.shrink(),
                    ),
                    const FormDivider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _saving ? null : () => _step(-1),
                            tooltip: l10n.previousDay,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: _saving ? null : _pickDay,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  AppDateFormat.weekdayDate(_day, language),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _saving ? null : () => _step(1),
                            tooltip: l10n.nextDay,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.duplicateNotCopied,
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                if (_error case final error?) FormErrorBox(error),
                Center(
                  child: TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context, DuplicateEdit()),
                    child: Text(l10n.duplicateEditFirst),
                  ),
                ),
              ],
            ),
          ),
        ),
        FormSaveBar(label: l10n.duplicate, saving: _saving, onPressed: _save),
      ],
    );
  }
}
