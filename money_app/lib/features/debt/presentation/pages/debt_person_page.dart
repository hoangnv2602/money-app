import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/debt_balance.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/finance/similar_person.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../reminder/presentation/pages/reminder_form_page.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../../transaction/presentation/pages/add_transaction_page.dart';
import '../../../transaction/presentation/pages/transaction_detail_page.dart';
import '../../domain/rename_debt_person.dart';
import '../widgets/debt_due_label.dart';
import 'person_picker_page.dart';

/// Các khoản vay/nợ với một người. [name] null = những khoản chưa ghi tên.
class DebtPersonPage extends StatefulWidget {
  final String? name;
  final String? currency;

  const DebtPersonPage({super.key, this.name, this.currency});

  @override
  State<DebtPersonPage> createState() => _DebtPersonPageState();
}

class _DebtPersonPageState extends State<DebtPersonPage> {
  final _finance = sl<FinanceService>();
  StreamSubscription<void>? _changes;

  late String? _name = widget.name;
  List<String> _others = const [];
  bool _renaming = false;

  DebtBalance? _balance;
  List<Transaction>? _transactions;
  Map<String, String> _currencies = const {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _changes = _finance.watchChanges().listen((_) => _load());
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    // Đổi dở từng khoản mà nạp lại thì màn hình nháy qua các số dư giữa chừng.
    if (_renaming) return;
    try {
      final key = DebtBalance.keyOf(_name ?? '');
      final currencies = await _finance.ownWalletCurrencies();
      final all = await sl<TransactionRepository>().getTransactions();
      final debts = await _finance.debts();
      final balance = debts
          .where((d) => d.currency == widget.currency && DebtBalance.keyOf(d.name) == key)
          .firstOrNull;
      if (!mounted || _renaming || key != DebtBalance.keyOf(_name ?? '')) return;

      setState(() {
        _error = null;
        _others = {
          for (final debt in debts)
            if (DebtBalance.keyOf(debt.name) != key) DebtBalance.keyOf(debt.name): debt.name,
        }.values.toList();
        _balance = balance;
        _currencies = currencies;
        _transactions = all
            .where((t) =>
                t.type.isDebt &&
                currencies.containsKey(t.walletId) &&
                (widget.currency == null || currencies[t.walletId] == widget.currency) &&
                DebtBalance.keyOf(t.counterparty ?? '') == key)
            .toList()
          ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
      });
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    }
  }

  Future<void> _pickName() async {
    final picked = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => PersonPickerPage(initialName: _name!, names: _others)),
    );
    if (picked != null && picked.isNotEmpty && picked != _name && mounted) await _rename(picked);
  }

  /// Luôn hỏi lại: màn chọn tên giữ cả tên gõ dở khi vuốt về, và gộp rồi thì không tách ra được.
  Future<void> _rename(String picked) async {
    final l10n = AppLocalizations.of(context)!;
    final name = _name!;
    final other = _others
        .where((other) => DebtBalance.keyOf(other) == DebtBalance.keyOf(picked))
        .firstOrNull;
    final target = other ?? picked;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(other == null
            ? l10n.debtRenameTitle(name, target)
            : l10n.mergeCategoryTitle(name, target)),
        content: Text(other == null
            ? l10n.debtRenameNote(name)
            : l10n.debtMergeNote(name, target)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(other == null ? l10n.save : l10n.mergeAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _renaming = true);
    String? error;
    try {
      await renameDebtPerson(name, target,
          transactions: sl<TransactionRepository>(), finance: _finance);
    } catch (e) {
      error = AppException.from(e).message;
    }
    if (!mounted) return;

    setState(() {
      _renaming = false;
      _error = error;
      if (error == null) _name = target;
    });
    if (error == null) await _load();
  }

  /// Mở form đã điền sẵn đúng số còn nợ; trả một phần thì người dùng sửa lại số.
  Future<void> _settle(DebtBalance balance) async {
    final type = balance.net > 0 ? TransactionType.debt : TransactionType.debtOut;
    final categoryName = balance.net > 0 ? 'Thu nợ' : 'Trả nợ';
    final categories = await sl<CategoryRepository>().getCategories();
    if (!mounted) return;

    // Danh mục có sẵn chỉ nhận ra được bằng tên. Không thấy thì để người dùng tự chọn.
    final category = categories
        .where((c) => c.isSystem && c.type == type.value && c.name == categoryName)
        .firstOrNull;

    await showFullScreenSheet<bool>(
      context: context,
      builder: (_) => AddTransactionPage(
        template: Transaction(
          id: '',
          walletId: balance.walletId,
          categoryId: category?.id,
          description: '',
          amount: Money.fromStorage(balance.net.abs()),
          type: type,
          transactionDate: DateTime.now(),
          counterparty: balance.name,
          createdAt: DateTime.now(),
        ),
      ),
    );
  }

  void _remind(AppLocalizations l10n, DebtBalance balance) {
    final amount =
        AppMoneyFormat.currency(Money.fromStorage(balance.net.abs()), balance.currency);

    showFullScreenSheet<void>(
      context: context,
      builder: (_) => ReminderFormPage(
        initialTitle: balance.net > 0
            ? l10n.debtRemindCollect(balance.name, amount)
            : l10n.debtRemindRepay(balance.name, amount),
        initialDate: balance.dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          _name ?? l10n.debtUnnamed,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_name != null)
            IconButton(
              icon: Icon(Icons.edit_outlined, color: AppTheme.textPrimary),
              tooltip: l10n.debtRename,
              onPressed: _renaming || _transactions == null ? null : _pickName,
            ),
        ],
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_error case final error?) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error, style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _load, child: Text(l10n.retry)),
          ],
        ),
      );
    }

    final transactions = _transactions;
    if (transactions == null || _renaming) return const Center(child: CircularProgressIndicator());
    if (transactions.isEmpty) {
      return Center(
        child: Text(l10n.debtPersonEmpty, style: TextStyle(color: AppTheme.textSecondary)),
      );
    }

    final similar = _name == null
        ? null
        : similarPerson(_name!, _others, language: l10n.localeName);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_balance case final balance?) ...[
          _buildBalance(l10n, balance),
          const SizedBox(height: 16),
        ],
        if (similar != null) ...[
          OutlinedButton.icon(
            onPressed: () => _rename(similar),
            icon: const Icon(Icons.merge_type),
            label: Text(l10n.debtMergeWith(similar)),
          ),
          const SizedBox(height: 16),
        ],
        if (_name == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l10n.debtUnnamedHint,
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          ),
        FormCard(children: [
          for (final (index, transaction) in transactions.indexed) ...[
            if (index > 0) const FormDivider(),
            _buildRow(l10n, transaction),
          ],
        ]),
      ],
    );
  }

  Widget _buildBalance(AppLocalizations l10n, DebtBalance balance) {
    final color = balance.net == 0
        ? AppTheme.textSecondary
        : balance.net > 0
            ? AppTheme.successColor
            : AppTheme.errorColor;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            balance.net == 0
                ? l10n.debtSettled
                : balance.net > 0
                    ? l10n.debtTheyOweMe
                    : l10n.debtIOweThem,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          MoneyText(
            AppMoneyFormat.currency(Money.fromStorage(balance.net.abs()), balance.currency),
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
          ),
          if (balance.dueDate case final due?) ...[
            const SizedBox(height: 4),
            DebtDueLabel(dueDate: due),
          ],
          if (balance.net != 0) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _settle(balance),
                    child: Text(balance.net > 0 ? l10n.debtCollect : l10n.debtRepay),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _remind(l10n, balance),
                    child: Text(l10n.debtSetReminder),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(AppLocalizations l10n, Transaction transaction) {
    final isFuture = transaction.transactionDate.isAfter(DateTime.now());

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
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
                      if (isFuture) l10n.debtNotCountedYet,
                      if (transaction.note?.trim() case final note? when note.isNotEmpty) note,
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
                color: transaction.type.isOutgoing
                    ? AppTheme.errorColor
                    : AppTheme.successColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
