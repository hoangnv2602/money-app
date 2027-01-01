import '../../../core/finance/debt_balance.dart';
import '../../../core/finance/similar_person.dart';
import '../../transaction/domain/entities/transaction.dart';
import 'planned_transaction.dart';

/// Một tên trong file gần giống người đã có ([target]); có phải cùng một người không thì người dùng quyết.
class ImportPersonMatch {
  final String name;
  final String target;

  const ImportPersonMatch(this.name, this.target);

  String get key => DebtBalance.keyOf(name);

  /// So với sổ nợ trước, rồi tới các tên đứng trước trong chính file đó.
  static List<ImportPersonMatch> find({
    required Iterable<PlannedTransaction> planned,
    required Iterable<Transaction> history,
    required Set<String> ownWalletIds,
    required String language,
  }) {
    final known = <String, String>{};
    for (final t in history) {
      final name = t.counterparty?.trim() ?? '';
      if (t.type.isDebt && name.isNotEmpty && ownWalletIds.contains(t.walletId)) {
        known.putIfAbsent(DebtBalance.keyOf(name), () => name);
      }
    }

    final matches = <String, ImportPersonMatch>{};
    for (final t in planned.where((t) => t.type.isDebt)) {
      final name = t.row.person.trim();
      final key = DebtBalance.keyOf(name);
      if (key.isEmpty || known.containsKey(key) || matches.containsKey(key)) continue;

      final target = similarPerson(name, known.values, language: language);
      if (target == null) {
        known[key] = name;
      } else {
        matches[key] = ImportPersonMatch(name, target);
      }
    }
    return matches.values.toList();
  }
}
