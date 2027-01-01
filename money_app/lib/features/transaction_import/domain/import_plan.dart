import '../../../core/utils/money.dart';
import '../../../core/utils/vietnamese_text.dart';
import '../../category/domain/entities/category.dart';
import '../../quick_entry/domain/category_guesser.dart';
import '../../transaction/domain/entities/transaction.dart';
import '../../wallet/domain/entities/wallet.dart';
import 'import_category_group.dart';
import 'import_issue.dart';
import 'import_row.dart';
import 'planned_transaction.dart';
import '../../../core/locale/app_text.dart';
import '../../../core/locale/system_names.dart';

/// Toàn bộ những gì sẽ xảy ra khi bấm Nhập, tính trước để người dùng xem.
class ImportPlan {
  static const _maxCategoryName = 100;

  final List<PlannedTransaction> transactions;
  final List<ImportIssue> issues;

  /// Số dòng đã có sẵn trong app nên bỏ qua.
  final int duplicates;

  /// Tên ví trong file (rỗng = file không ghi) và ví sẽ nhận.
  final Map<String, Wallet> wallets;
  final List<ImportCategoryGroup> categoryGroups;

  const ImportPlan({
    required this.transactions,
    required this.issues,
    required this.duplicates,
    required this.wallets,
    required this.categoryGroups,
  });

  /// Số dư từng ví hôm nay thay đổi bao nhiêu, theo đơn vị lưu trữ. Khoản ghi trước cho ngày
  /// sau chưa đổi số dư, bù luôn cho nó là hôm nay lệch.
  Map<String, int> get balanceChanges {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final changes = <String, int>{};
    for (final t in transactions) {
      if (!t.row.date.isBefore(tomorrow)) continue;
      final amount = Money.toStorage(t.row.amount);
      changes[t.walletId] = (changes[t.walletId] ?? 0) + (t.type.isOutgoing ? -amount : amount);
    }
    return changes;
  }

  /// [walletChoices] và [categoryChoices] là những gì người dùng tự chọn, thắng phần đoán.
  factory ImportPlan.build({
    required List<ImportRow> rows,
    required List<ImportIssue> issues,
    required List<Wallet> wallets,
    required List<Category> categories,
    required List<Transaction> history,
    required Wallet defaultWallet,
    Map<String, Wallet> walletChoices = const {},
    Map<String, Category> categoryChoices = const {},
  }) {
    final walletOf = <String, Wallet>{};
    final problems = [...issues];
    final planned = <PlannedTransaction>[];
    final groups = <String, ImportCategoryGroup>{};
    final byName = <String, List<Category>>{};
    for (final c in categories) {
      // File xuất lúc app để tiếng Anh ghi tên tiếng Anh của danh mục có sẵn.
      for (final name in {c.name, if (c.isSystem) ...[englishCategoryName(c.name) ?? c.name, c.label]}) {
        byName.putIfAbsent(_key(name), () => []).add(c);
      }
    }
    final existing = <String, int>{};
    for (final t in history) {
      final key = _duplicateKey(t.walletId, t.transactionDate, t.amount, t.type.isOutgoing, t.note);
      existing[key] = (existing[key] ?? 0) + 1;
    }
    var duplicates = 0;

    for (final row in rows) {
      final wallet = walletOf.putIfAbsent(
        row.wallet,
        () =>
            walletChoices[row.wallet] ??
            wallets
                .where((w) =>
                    _key(w.name) == _key(row.wallet) &&
                    (row.currency.isEmpty || w.currency == row.currency))
                .firstOrNull ??
            defaultWallet,
      );
      if (row.currency.isNotEmpty && row.currency != wallet.currency) {
        problems.add(ImportIssue(
            row.line, appText.importWrongCurrency(row.currency, wallet.currency)));
        continue;
      }

      final sameName = byName[_key(row.category)] ?? const <Category>[];
      final isOutgoing = row.isOutgoing ??
          (sameName.isEmpty ? true : _isOutgoing(sameName.first.type));

      // Hai ly cà phê giống hệt trong một ngày là chuyện thường, nên đếm số lần chứ không
      // chỉ hỏi "đã có chưa".
      final key = _duplicateKey(wallet.id, row.date, row.amount, isOutgoing, row.note);
      if ((existing[key] ?? 0) > 0) {
        existing[key] = existing[key]! - 1;
        duplicates++;
        continue;
      }

      if (row.kind == ImportKind.transfer || row.kind == ImportKind.adjustment) {
        // Hai vế chuyển ví phải do server ghép đôi, mà file có thể chỉ có một vế. Ghi thành
        // điều chỉnh thì số dư vẫn đúng và không bị tính là thu chi.
        planned.add(PlannedTransaction(
          row: row,
          walletId: wallet.id,
          type: isOutgoing
              ? TransactionType.adjustmentDecrease
              : TransactionType.adjustmentIncrease,
        ));
        continue;
      }

      final usable = categories.where((c) => _isOutgoing(c.type) == isOutgoing).toList();
      var category = sameName.where((c) => _isOutgoing(c.type) == isOutgoing).firstOrNull;
      if (category == null && row.category.isEmpty && row.kind != ImportKind.debt) {
        category = CategoryGuesser.guess(row.note, categories: usable, history: history);
      }

      String? newKey;
      if (category == null) {
        final groupKey = ImportCategoryGroup.keyOf(row.category, isOutgoing);
        final group = groups[groupKey];
        category = group != null
            ? group.category
            : categoryChoices[groupKey] ?? _defaultCategory(row, isOutgoing, usable);
        groups[groupKey] = ImportCategoryGroup(
          name: group?.name ??
              (row.category.length > _maxCategoryName
                  ? row.category.substring(0, _maxCategoryName)
                  : row.category),
          isOutgoing: isOutgoing,
          count: (group?.count ?? 0) + 1,
          category: category,
        );
        if (category == null) newKey = groupKey;
      }

      planned.add(PlannedTransaction(
        row: row,
        walletId: wallet.id,
        type: category == null
            ? (isOutgoing ? TransactionType.expense : TransactionType.income)
            : TransactionTypeExtension.fromValue(category.type),
        category: category,
        newCategoryKey: newKey,
      ));
    }

    problems.sort((a, b) => a.line.compareTo(b.line));
    return ImportPlan(
      transactions: planned,
      issues: problems,
      duplicates: duplicates,
      wallets: walletOf,
      categoryGroups: groups.values.toList()..sort((a, b) => b.count.compareTo(a.count)),
    );
  }

  static Category? _defaultCategory(ImportRow row, bool isOutgoing, List<Category> usable) {
    Category? named(String name) =>
        usable.where((c) => c.isSystem && c.name == name).firstOrNull;

    if (row.kind == ImportKind.debt) return named(isOutgoing ? 'Cho vay' : 'Đi vay');
    if (row.category.isEmpty && !isOutgoing) return named('Thu nhập khác');
    return null;
  }

  static bool _isOutgoing(int type) => TransactionTypeExtension.fromValue(type).isOutgoing;

  static String _key(String text) => VietnameseText.fold(text.trim());

  static String _duplicateKey(
      String walletId, DateTime date, double amount, bool isOutgoing, String? note) {
    final day = date.toLocal();
    return '$walletId|${day.year}-${day.month}-${day.day}|${Money.toStorage(amount)}|'
        '$isOutgoing|${_key(note ?? '')}';
  }
}
