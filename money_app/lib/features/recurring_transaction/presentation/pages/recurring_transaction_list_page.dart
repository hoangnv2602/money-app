import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../cubit/recurring_transaction_cubit.dart';
import 'recurring_transaction_form_page.dart';

/// Danh sách quy tắc sinh giao dịch định kỳ của người dùng.
///
/// Quy tắc chỉ mô tả "khi nào sinh cái gì" — giao dịch thật do job nền ở server tạo ra
/// khi tới hạn, nên ở đây chỉ quản lý quy tắc, không phải giao dịch.
class RecurringTransactionListPage extends StatefulWidget {
  const RecurringTransactionListPage({super.key});

  @override
  State<RecurringTransactionListPage> createState() => _RecurringListPageState();
}

class _RecurringListPageState extends State<RecurringTransactionListPage> {
  late final RecurringTransactionCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<RecurringTransactionCubit>()..loadRecurringTransactions();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _reload() => _cubit.loadRecurringTransactions();

  Future<void> _openForm([RecurringTransaction? item]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RecurringTransactionFormPage(recurringTransaction: item)),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RecurringTransactionCubit>.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Giao dịch định kỳ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<RecurringTransactionCubit, RecurringTransactionState>(
          builder: (context, state) {
            if (state is RecurringTransactionLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is RecurringTransactionError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
                    const SizedBox(height: 12),
                    const Text(
                      'Không tải được danh sách',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _reload, child: const Text('Thử lại')),
                  ],
                ),
              );
            }

            final items =
                state is RecurringTransactionLoaded ? state.recurringTransactions : const [];

            if (items.isEmpty) return _buildEmptyState();

            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _buildItem(items[index]),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Thêm quy tắc'),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.repeat, size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            const Text(
              'Chưa có giao dịch định kỳ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tạo quy tắc cho những khoản lặp lại như tiền nhà, lương, '
              'phí thuê bao — app sẽ tự ghi giao dịch khi đến hạn.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Tạo quy tắc'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(RecurringTransaction item) {
    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);
    final dateFormat = DateFormat('dd/MM/yyyy');
    final isIncome = item.transactionType == 1;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Opacity(
        // Quy tắc đã tắt vẫn hiện nhưng làm mờ, để người dùng biết nó không còn chạy.
        opacity: item.isActive ? 1 : 0.55,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: (isIncome ? Colors.green : AppTheme.primaryColor)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.repeat,
              color: isIncome ? Colors.green : AppTheme.primaryColor,
              size: 20,
            ),
          ),
          title: Text(
            item.description,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                [
                  item.frequencyLabel,
                  if (item.categoryName != null) item.categoryName!,
                  if (item.walletName != null) item.walletName!,
                ].join(' • '),
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                item.isActive
                    ? 'Lần tới: ${dateFormat.format(item.nextOccurrence)}'
                    : 'Đã tạm dừng',
                style: TextStyle(
                  fontSize: 12,
                  color: item.isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}${format.format(item.amount)} đ',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: isIncome ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Giữ để xoá',
                style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
              ),
            ],
          ),
          onTap: () => _openForm(item),
          onLongPress: () => _confirmDelete(item),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(RecurringTransaction item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá quy tắc'),
        content: Text(
          'Xoá "${item.description}"? Các giao dịch đã sinh trước đó vẫn được giữ lại.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await _cubit.deleteRecurringTransaction(item.id);
  }
}
