import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../../core/sync/sync_manager.dart';
import '../../../core/sync/models/sync_models.dart';
import '../../../core/di/injection.dart';
import '../datasources/transaction_local_datasource.dart';
import '../datasources/transaction_remote_datasource.dart';

/// Transaction repository implementation with offline-first sync
class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionRemoteDataSource remoteDataSource;
  final TransactionLocalDataSource localDataSource;
  final SyncManager syncManager;

  TransactionRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.syncManager,
  });

  @override
  Future<List<Transaction>> getTransactions({
    String? bookId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Always read from local SQLite first (source of truth)
    try {
      return await localDataSource.getTransactions(
        bookId: bookId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      // If local fails, try remote
      final remoteData = await remoteDataSource.getTransactions(
        bookId: bookId,
        startDate: startDate,
        endDate: endDate,
      );
      // Save to local for next time
      await localDataSource.saveTransactions(remoteData);
      return remoteData;
    }
  }

  @override
  Future<Transaction> createTransaction(Map<String, dynamic> data) async {
    // Create locally first
    final transaction = Transaction.fromJson(data);

    // Save to local SQLite immediately
    await localDataSource.saveTransaction(transaction);

    // Queue for background sync - DO NOT WAIT
    syncManager.queueTransaction(
      transactionId: transaction.id,
      data: data,
      action: SyncActionType.create,
      priority: 0,
    );

    return transaction;
  }

  @override
  Future<Transaction> updateTransaction(String id, Map<String, dynamic> data) async {
    // Update locally first
    final transaction = await remoteDataSource.updateTransaction(id, data);

    // Save updated version to local
    await localDataSource.saveTransaction(transaction);

    // Queue for background sync
    syncManager.queueTransaction(
      transactionId: id,
      data: data,
      action: SyncActionType.update,
      priority: 1, // Higher priority for updates
    );

    return transaction;
  }

  @override
  Future<void> deleteTransaction(String id) async {
    // Delete from local first
    await localDataSource.deleteTransaction(id);

    // Queue for background sync (server-side delete)
    syncManager.queueTransaction(
      transactionId: id,
      data: {'id': id},
      action: SyncActionType.delete,
      priority: 2, // Highest priority for deletes
    );
  }

  @override
  Future<Transaction?> getTransaction(String id) async {
    return localDataSource.getTransaction(id);
  }
}

/// Wallet repository implementation with offline-first sync
class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;
  final WalletLocalDataSource localDataSource;

  WalletRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Wallet>> getWallets({String? customerId}) async {
    // Read from local first
    try {
      final localWallets = await localDataSource.getWallets(customerId: customerId);
      if (localWallets.isNotEmpty) {
        return localWallets;
      }
    } catch (_) {
      // Local failed, fall through to remote
    }

    // Fetch from remote
    final remoteWallets = await remoteDataSource.getWallets(customerId: customerId);

    // Save to local
    await localDataSource.saveWallets(remoteWallets);

    return remoteWallets;
  }

  @override
  Future<Wallet> createWallet(Map<String, dynamic> data) async {
    final wallet = await remoteDataSource.createWallet(
      name: data['name'] as String,
      currency: data['currency'] as String,
      walletType: data['walletType'] as int,
      bankName: data['bankName'] as String?,
      goalAmount: data['goalAmount'] as double?,
      endDate: data['endDate'] as DateTime?,
      initialBalance: data['initialBalance'] as double? ?? 0,
      color: data['color'] as String? ?? '#2563EB',
      isDefault: data['isDefault'] as bool? ?? false,
      excludeFromTotal: data['excludeFromTotal'] as bool? ?? false,
      customerId: data['customerId'] as String? ?? '1',
    );

    // Save to local
    await localDataSource.saveWallet(wallet);

    // Queue for sync
    sl<SyncManager>().queueWallet(
      walletId: wallet.id,
      data: data,
      action: SyncActionType.create,
    );

    return wallet;
  }

  @override
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data) async {
    final wallet = await remoteDataSource.updateWallet(id, data);
    await localDataSource.saveWallet(wallet);

    sl<SyncManager>().queueWallet(
      walletId: id,
      data: data,
      action: SyncActionType.update,
    );

    return wallet;
  }

  @override
  Future<void> deleteWallet(String id) async {
    await remoteDataSource.deleteWallet(id);
    await localDataSource.deleteWallet(id);

    sl<SyncManager>().queueWallet(
      walletId: id,
      data: {'id': id},
      action: SyncActionType.delete,
    );
  }
}

/// Category repository implementation
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remoteDataSource;

  CategoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Category>> getCategories() async {
    return remoteDataSource.getCategories();
  }
}

/// Budget repository implementation
class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetRemoteDataSource remoteDataSource;

  BudgetRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Budget>> getBudgets({String? bookId}) async {
    return remoteDataSource.getBudgets(bookId: bookId);
  }
}

/// Book repository implementation
class BookRepositoryImpl implements BookRepository {
  final BookRemoteDataSource remoteDataSource;

  BookRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Book>> getBooks() async {
    return remoteDataSource.getBooks();
  }
}

/// Subscription repository implementation
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDataSource remoteDataSource;

  SubscriptionRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Subscription>> getSubscriptions() async {
    return remoteDataSource.getSubscriptions();
  }
}

/// Recurring repository implementation
class RecurringRepositoryImpl implements RecurringRepository {
  final RecurringRemoteDataSource remoteDataSource;

  RecurringRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<RecurringTransaction>> getRecurringTransactions() async {
    return remoteDataSource.getRecurringTransactions();
  }
}