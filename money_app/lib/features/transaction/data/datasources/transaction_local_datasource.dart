import 'package:sqflite/sqflite.dart' hide Transaction;
import '../../../../core/database/app_database.dart';
import '../../domain/entities/transaction.dart';

abstract class TransactionLocalDataSource {
  Future<List<Transaction>> getTransactions({
    String? bookId,
    DateTime? startDate,
    DateTime? endDate,
  });
  Future<Transaction?> getTransaction(String id);
  Future<void> saveTransaction(Transaction transaction);
  Future<void> saveTransactions(List<Transaction> transactions);
  Future<void> deleteTransaction(String id);
  Future<void> clearTransactions();
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final AppDatabase _database;

  TransactionLocalDataSourceImpl(this._database);

  @override
  Future<List<Transaction>> getTransactions({
    String? bookId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    String? where;
    List<Object?>? whereArgs;

    if (bookId != null && startDate != null && endDate != null) {
      where = 'book_id = ? AND transaction_date >= ? AND transaction_date <= ?';
      whereArgs = [
        bookId,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ];
    } else if (bookId != null) {
      where = 'book_id = ?';
      whereArgs = [bookId];
    }

    final results = await AppDatabase.query(
      'transactions',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'transaction_date DESC',
    );

    return results.map((map) => _mapToTransaction(map)).toList();
  }

  @override
  Future<Transaction?> getTransaction(String id) async {
    final results = await AppDatabase.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return _mapToTransaction(results.first);
  }

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    await AppDatabase.insert('transactions', _transactionToMap(transaction));
  }

  @override
  Future<void> saveTransactions(List<Transaction> transactions) async {
    for (final transaction in transactions) {
      await saveTransaction(transaction);
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await AppDatabase.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> clearTransactions() async {
    await AppDatabase.clearTable('transactions');
  }

  Transaction _mapToTransaction(Map<String, dynamic> map) {
    return Transaction.fromJson({
      'id': map['id'],
      'bookId': map['book_id'],
      'walletId': map['wallet_id'],
      'categoryId': map['category_id'],
      'description': map['description'],
      'amount': map['amount'],
      'transactionType': map['transaction_type'],
      'transactionDate': map['transaction_date'],
      'note': map['note'],
      'color': map['color'],
      'isRecurring': map['is_recurring'] == 1,
      'createdAt': map['created_at'],
    });
  }

  Map<String, dynamic> _transactionToMap(Transaction transaction) {
    return {
      'id': transaction.id,
      'book_id': transaction.bookId,
      'wallet_id': transaction.walletId,
      'category_id': transaction.categoryId,
      'description': transaction.description,
      'amount': transaction.amount,
      'transaction_type': transaction.type.value,
      'transaction_date': transaction.transactionDate.toIso8601String(),
      'note': transaction.note,
      'color': transaction.color,
      'is_recurring': transaction.isRecurring ? 1 : 0,
      'created_at': transaction.createdAt.toIso8601String(),
    };
  }
}