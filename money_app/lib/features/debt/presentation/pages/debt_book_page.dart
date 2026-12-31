import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/debt_balance.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../transaction/presentation/pages/add_transaction_page.dart';
import '../widgets/debt_due_label.dart';
import '../widgets/person_avatar.dart';
import 'debt_person_page.dart';

/// Ai nợ mình, mình nợ ai, còn bao nhiêu. Tính từ các giao dịch Vay/Nợ có ghi tên người.
class DebtBookPage extends StatefulWidget {
  const DebtBookPage({super.key});

  @override
  State<DebtBookPage> createState() => _DebtBookPageState();
}

class _DebtBookPageState extends State<DebtBookPage> {
  final _finance = sl<FinanceService>();
  StreamSubscription<void>? _changes;

  List<DebtBalance>? _debts;
  int _unnamed = 0;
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
    try {
      final debts = await _finance.debts();
      final unnamed = await _finance.unnamedDebtCount();
      if (!mounted) return;
      setState(() {
        _debts = debts;
        _unnamed = unnamed;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    }
  }

  void _add() => showFullScreenSheet<bool>(
        context: context,
        builder: (_) => const AddTransactionPage(initialTab: AddTransactionPage.debtTab),
      );

  void _open(DebtPersonPage page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          l10n.debtBook,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: _buildBody(l10n),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: Text(l10n.addDebt),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final debts = _debts;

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
    if (debts == null) return const Center(child: CircularProgressIndicator());

    final owedToMe = debts.where((d) => d.net > 0).toList();
    final iOwe = debts.where((d) => d.net < 0).toList();
    final settled = debts.where((d) => d.net == 0).toList();

    return ListView(
      // Chừa chỗ cho nút nổi, không thì nó đè lên dòng cuối.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        if (debts.isEmpty) _buildEmpty(l10n),
        // Mỗi loại tiền một thẻ: cộng USD với VND ra một con số vô nghĩa.
        for (final currency in {for (final d in [...owedToMe, ...iOwe]) d.currency})
          _buildSummary(l10n, currency, debts),
        ..._buildSection(l10n.debtOwedToMe, owedToMe, AppTheme.successColor),
        ..._buildSection(l10n.debtIOwe, iOwe, AppTheme.errorColor),
        ..._buildSection(l10n.debtSettled, settled, AppTheme.textSecondary),
        if (_unnamed > 0) ...[
          const SizedBox(height: 16),
          FormCard(children: [
            FormFieldRow(
              icon: Icons.person_off_outlined,
              iconColor: AppTheme.warningColor,
              label: l10n.debtUnnamedHint,
              value: l10n.debtUnnamedCount(_unnamed),
              onTap: () => _open(const DebtPersonPage()),
            ),
          ]),
        ],
        if (debts.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.debtBookExplain,
            style: TextStyle(fontSize: 12, height: 1.4, color: AppTheme.textSecondary),
          ),
        ],
      ],
    );
  }

  Widget _buildEmpty(AppLocalizations l10n) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Column(
          children: [
            Icon(Icons.handshake_outlined, size: 48, color: AppTheme.textSecondary),
            const SizedBox(height: 12),
            Text(
              l10n.debtBookEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.4, color: AppTheme.textSecondary),
            ),
          ],
        ),
      );

  Widget _buildSummary(AppLocalizations l10n, String currency, List<DebtBalance> debts) {
    int sum(bool Function(int net) match) => debts
        .where((d) => d.currency == currency && match(d.net))
        .fold(0, (total, d) => total + d.net.abs());
    String money(int amount) => AppMoneyFormat.currency(Money.fromStorage(amount), currency);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          MoneyRow(
            label: l10n.debtOwedToMe,
            amount: money(sum((net) => net > 0)),
            color: AppTheme.successColor,
          ),
          const SizedBox(height: 10),
          MoneyRow(
            label: l10n.debtIOwe,
            amount: money(sum((net) => net < 0)),
            color: AppTheme.errorColor,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSection(String title, List<DebtBalance> debts, Color color) {
    if (debts.isEmpty) return const [];

    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
        child: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
        ),
      ),
      FormCard(children: [
        for (final (index, debt) in debts.indexed) ...[
          if (index > 0) const FormDivider(indent: 68),
          InkWell(
            onTap: () => _open(DebtPersonPage(name: debt.name, currency: debt.currency)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  PersonAvatar(name: debt.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          debt.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (debt.dueDate case final due?) DebtDueLabel(dueDate: due),
                      ],
                    ),
                  ),
                  MoneyText(
                    AppMoneyFormat.currency(Money.fromStorage(debt.net.abs()), debt.currency),
                    maxShare: 0.45,
                    style: TextStyle(fontWeight: FontWeight.w600, color: color),
                  ),
                ],
              ),
            ),
          ),
        ],
      ]),
    ];
  }
}
