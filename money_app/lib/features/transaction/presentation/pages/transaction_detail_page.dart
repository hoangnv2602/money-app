import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../event/domain/repositories/event_repository.dart';
import '../../domain/entities/transaction.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/repositories/transaction_photo_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../widgets/duplicate_sheet.dart';
import '../widgets/photo_widgets.dart';
import 'add_transaction_page.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

/// Chi tiết một giao dịch: xem, sửa, sao chép, xoá.
class TransactionDetailPage extends StatefulWidget {
  final Transaction transaction;

  /// Nạp lại dữ liệu cho màn hình phía sau, chạy xong mới đóng màn này.
  ///
  /// Chờ ở đây thay vì để màn kia tự nạp sau khi điều hướng: người dùng nhìn thấy
  /// vòng quay ngay trên nút vừa bấm, rồi quay ra một danh sách đã đúng — thay vì ra
  /// tới nơi mới thấy dòng vừa xoá biến mất.
  final Future<void> Function()? onChanged;

  const TransactionDetailPage({
    super.key,
    required this.transaction,
    this.onChanged,
  });

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  late Transaction _transaction;

  /// Đang xoá và chờ nạp lại; khoá các nút để không bấm chồng.
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _transaction = widget.transaction;
    _loadCurrencies();
    _loadEventName();
    _loadPhotos();
  }

  List<Future<Uint8List>> _photos = const [];

  Future<void> _loadPhotos() async {
    final repository = sl<TransactionPhotoRepository>();
    final ids = await repository.idsOf(_transaction.id);
    if (!mounted || ids.isEmpty) return;
    setState(() => _photos = [for (final id in ids) repository.load(_transaction.id, id)]);
  }

  /// Giao dịch không mang loại tiền, phải hỏi ví của nó. Trống thì chưa gắn đơn vị.
  Map<String, String> _currencies = const {};

  Future<void> _loadCurrencies() async {
    final currencies = await sl<FinanceService>().walletCurrencies();
    if (mounted) setState(() => _currencies = currencies);
  }

  String? _eventName;

  Future<void> _loadEventName() async {
    final id = _transaction.eventId;
    if (id == null) return;

    final events = await sl<EventRepository>().getLocalEvents();
    final name = events.where((e) => e.id == id).firstOrNull?.name;
    if (mounted) setState(() => _eventName = name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Chuyển tiền sửa không được: nó là hai bản ghi đối ứng, sửa một vế là hai
          // ví lệch nhau. Muốn đổi thì xoá rồi chuyển lại.
          if (!_transaction.isTransfer && _transaction.canEdit)
            TextButton(
              onPressed: _openEdit,
              child: Text(
                l10n.edit,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSummaryCard(),
          // Chuyển tiền trong ví người khác: không sao chép được, cũng không xoá được.
          if (_transaction.canEdit || !_transaction.isTransfer) ...[
            const SizedBox(height: 24),
            _buildActions(l10n),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final isOutgoing = _transaction.type.isOutgoing;
    final amount = AppMoneyFormat.signed(
      _transaction.amount,
      _currencies[_transaction.walletId] ?? '',
      positive: !isOutgoing,
    );
    final dateFormat =
        DateFormat('EEEE, d MMMM y', Localizations.localeOf(context).languageCode);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _transaction.isTransfer ? Icons.swap_horiz : Icons.receipt_long,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _transaction.title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          MoneyText(
            amount,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              // Chuyển tiền và điều chỉnh số dư để màu trung tính: không phải khoản thu hay chi.
              color: _transaction.isTransfer || _transaction.isAdjustment
                  ? AppTheme.textPrimary
                  : (isOutgoing ? Colors.red : Colors.green),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.calendar_today_outlined,
            dateFormat.format(_transaction.transactionDate),
          ),
          if (_transaction.walletName != null) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.account_balance_wallet_outlined,
              _transaction.walletName!,
            ),
          ],
          if (_transaction.subtitle != null) ...[
            const SizedBox(height: 12),
            _buildInfoRow(Icons.notes, _transaction.subtitle!),
          ],
          if (_transaction.dueDate case final due?) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.event_outlined,
              AppLocalizations.of(context)!.debtDueOn(AppDateFormat.date(due)),
            ),
          ],
          if (_eventName case final name?) ...[
            const SizedBox(height: 12),
            _buildInfoRow(Icons.luggage_outlined, name),
          ],
          if (_photos.isNotEmpty) ...[
            const SizedBox(height: 16),
            PhotoStrip(photos: _photos),
            const SizedBox(height: 4),
          ],
          if (_transaction.excludeFromReport) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.visibility_off_outlined,
              AppLocalizations.of(context)!.excludeFromReport,
            ),
          ],
          if (_transaction.createdByName case final name?) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.person_outline,
              AppLocalizations.of(context)!.recordedByLong(name),
            ),
          ],
          if (!_transaction.canEdit) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.lock_outline,
              AppLocalizations.of(context)!.readOnlyTransactionNote,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 15, color: AppTheme.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (!_transaction.isTransfer) ...[
            _buildAction(
              Icons.copy_all_outlined,
              l10n.duplicate,
              AppTheme.primaryColor,
              _openDuplicate,
            ),
            if (_transaction.canEdit) const Divider(height: 1, indent: 16, endIndent: 16),
          ],
          if (_transaction.canEdit)
            _buildAction(
              Icons.delete_outline,
              l10n.deleteTransactionAction,
              Colors.red,
              _confirmDelete,
              busy: _working,
            ),
        ],
      ),
    );
  }

  Widget _buildAction(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap, {
    bool busy = false,
  }) {
    return InkWell(
      onTap: _working ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              )
            else
              Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: _working ? color.withValues(alpha: 0.5) : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEdit() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(existing: _transaction),
    );

    // Sửa xong thì đóng luôn màn chi tiết: nội dung ở đây đã cũ, và sổ giao dịch phía
    // sau mới là nơi thấy được kết quả.
    if (saved != true || !mounted) return;

    await widget.onChanged?.call();
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _openDuplicate() async {
    final wallets = await sl<WalletRepository>().getWallets();
    if (!mounted) return;

    // Ví đã lưu trữ hoặc chỉ được xem thì không ghi thêm vào đó được: mở form để chọn ví khác.
    final wallet = wallets.where((w) => w.id == _transaction.walletId).firstOrNull;
    if (wallet == null || !wallet.isActive || !wallet.canWrite || _transaction.isAdjustment) {
      return _duplicateInForm();
    }

    final result = await showDuplicateSheet(
      context,
      source: _transaction,
      currency: wallet.currency,
    );
    if (!mounted) return;

    switch (result) {
      case null:
        return;
      case DuplicateEdit():
        return _duplicateInForm();
      case DuplicateSaved(:final transaction):
        await widget.onChanged?.call();
        if (mounted) await _offerToView(transaction);
    }
  }

  Future<void> _offerToView(Transaction created) async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);

    final view = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.duplicateDone),
        content: Text(l10n.duplicateDoneOn(AppDateFormat.date(created.transactionDate))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.close),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.viewAction),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (view != true) return navigator.pop(true);

    await navigator.pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) => TransactionDetailPage(
          transaction: _transaction.copiedAs(created),
          onChanged: widget.onChanged,
        ),
      ),
    );
  }

  Future<void> _duplicateInForm() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(template: _transaction),
    );

    if (saved != true || !mounted) return;

    await widget.onChanged?.call();
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteTransactionAction),
        content: Text(
          _transaction.isTransfer
              // Xoá một vế mà giữ vế kia thì hai ví lệch nhau vĩnh viễn.
              ? l10n.deleteTransferConfirmMessage
              : l10n.deleteTransactionConfirmMessage(_transaction.title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final navigator = Navigator.of(context);

    setState(() => _working = true);

    try {
      // Gọi thẳng repository chứ không dựng thêm một TransactionCubit: cubit đăng ký
      // kiểu factory nên ở đây sẽ ra một instance mới và nó lại nạp lại toàn bộ lịch sử.
      await sl<TransactionRepository>().deleteTransaction(_transaction.id);

      // Nạp lại danh sách phía sau **trước khi** đóng màn này.
      await widget.onChanged?.call();
      if (!mounted) return;

      AppLog.info('Đã xoá giao dịch');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;

      setState(() => _working = false);
      AppLog.error('Không xoá được: $e');
    }
  }
}
