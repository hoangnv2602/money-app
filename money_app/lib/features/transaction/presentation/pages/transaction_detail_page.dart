import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import 'add_transaction_page.dart';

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
  }

  bool get _isOutgoing =>
      _transaction.type == TransactionType.expense ||
      _transaction.type == TransactionType.transferOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Chuyển tiền sửa không được: nó là hai bản ghi đối ứng, sửa một vế là hai
          // ví lệch nhau. Muốn đổi thì xoá rồi chuyển lại.
          if (!_transaction.isTransfer)
            TextButton(
              onPressed: _openEdit,
              child: const Text(
                'Sửa',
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
          const SizedBox(height: 24),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final amount = NumberFormat.decimalPattern().format(_transaction.amount);
    final dateFormat = DateFormat('EEEE, d MMMM y', 'vi');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            amount,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              // Chuyển tiền để màu trung tính: nó không phải khoản thu hay chi.
              color: _transaction.isTransfer
                  ? AppTheme.textPrimary
                  : (_isOutgoing ? Colors.red : Colors.green),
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
            style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (!_transaction.isTransfer) ...[
            _buildAction(
              Icons.copy_all_outlined,
              'Sao chép',
              AppTheme.primaryColor,
              _openDuplicate,
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
          ],
          _buildAction(
            Icons.delete_outline,
            'Xoá giao dịch',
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
      builder: (_) => AddTransactionSheet(
        height: MediaQuery.of(context).size.height,
        existing: _transaction,
      ),
    );

    // Sửa xong thì đóng luôn màn chi tiết: nội dung ở đây đã cũ, và sổ giao dịch phía
    // sau mới là nơi thấy được kết quả.
    if (saved != true || !mounted) return;

    await widget.onChanged?.call();
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _openDuplicate() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(
        height: MediaQuery.of(context).size.height,
        template: _transaction,
      ),
    );

    if (saved != true || !mounted) return;

    await widget.onChanged?.call();
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá giao dịch'),
        content: Text(
          _transaction.isTransfer
              // Xoá một vế mà giữ vế kia thì hai ví lệch nhau vĩnh viễn.
              ? 'Xoá lần chuyển tiền này? Cả hai vế ở hai ví đều bị xoá.'
              : 'Xoá "${_transaction.title}"? Số dư ví sẽ được tính lại.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _working = true);

    try {
      // Gọi thẳng repository chứ không dựng thêm một TransactionCubit: cubit đăng ký
      // kiểu factory nên ở đây sẽ ra một instance mới và nó lại nạp lại toàn bộ lịch sử.
      await sl<TransactionRepository>().deleteTransaction(_transaction.id);

      // Nạp lại danh sách phía sau **trước khi** đóng màn này.
      await widget.onChanged?.call();
      if (!mounted) return;

      messenger.showSnackBar(const SnackBar(content: Text('Đã xoá giao dịch')));
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;

      setState(() => _working = false);
      messenger.showSnackBar(SnackBar(content: Text('Không xoá được: $e')));
    }
  }
}
