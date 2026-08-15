import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/book/data/datasources/book_remote_datasource.dart';
import '../../features/book/data/repositories/book_repository_impl.dart';
import '../../features/book/domain/repositories/book_repository.dart';
import '../../features/book/presentation/cubit/book_cubit.dart';
import '../../features/budget/data/datasources/budget_remote_datasource.dart';
import '../../features/budget/data/repositories/budget_repository_impl.dart';
import '../../features/budget/domain/repositories/budget_repository.dart';
import '../../features/budget/presentation/cubit/budget_cubit.dart';
import '../../features/category/data/datasources/category_remote_datasource.dart';
import '../../features/category/data/repositories/category_repository_impl.dart';
import '../../features/category/domain/repositories/category_repository.dart';
import '../../features/category/presentation/cubit/category_cubit.dart';
import '../../features/recurring_transaction/data/datasources/recurring_remote_datasource.dart';
import '../../features/recurring_transaction/data/repositories/recurring_repository_impl.dart';
import '../../features/recurring_transaction/domain/repositories/recurring_repository.dart';
import '../../features/recurring_transaction/presentation/cubit/recurring_cubit.dart';
import '../../features/subscription/data/datasources/subscription_remote_datasource.dart';
import '../../features/subscription/data/repositories/subscription_repository_impl.dart';
import '../../features/subscription/domain/repositories/subscription_repository.dart';
import '../../features/subscription/presentation/cubit/subscription_cubit.dart';
import '../../features/transaction/data/datasources/transaction_local_datasource.dart';
import '../../features/transaction/data/datasources/transaction_remote_datasource.dart';
import '../../features/transaction/data/repositories/transaction_repository_impl.dart';
import '../../features/transaction/domain/repositories/transaction_repository.dart';
import '../../features/transaction/presentation/cubit/transaction_cubit.dart';
import '../../features/wallet/data/datasources/wallet_local_datasource.dart';
import '../../features/wallet/data/datasources/wallet_remote_datasource.dart';
import '../../features/wallet/data/repositories/wallet_repository_impl.dart';
import '../../features/wallet/domain/repositories/wallet_repository.dart';
import '../../features/wallet/presentation/cubit/wallet_cubit.dart';
import '../database/app_database.dart';
import '../sync/dao/sync_dao.dart';
import '../sync/models/sync_models.dart';
import '../sync/services/connectivity_service.dart';
import '../sync/services/retry_handler.dart';
import '../sync/services/sync_logger.dart';
import '../sync/services/sync_scheduler.dart';
import '../sync/sync_executor.dart';
import '../sync/sync_manager.dart';
import '../sync/sync_service.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // ========== External Dependencies ==========
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);
  sl.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
  sl.registerSingleton<Connectivity>(Connectivity());

  // ========== Logger ==========
  sl.registerSingleton<Logger>(Logger(
    level: Level.debug,
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
    ),
  ));

  // ========== Dio ==========
  sl.registerSingleton<Dio>(_createDio());

  // ========== Core Services ==========
  sl.registerSingleton<ApiService>(ApiService(sl<Dio>()));
  sl.registerSingleton<AuthService>(AuthService(
    apiService: sl<ApiService>(),
    secureStorage: sl<FlutterSecureStorage>(),
    prefs: sl<SharedPreferences>(),
  ));

  // ========== SYNC SERVICES ==========

  // Sync Logger (must be registered first)
  sl.registerSingleton<SyncLogger>(SyncLogger(logger: sl<Logger>(), prefix: 'Sync'));

  // Connectivity Service
  sl.registerSingleton<ConnectivityService>(ConnectivityService(
    connectivity: sl<Connectivity>(),
    logger: sl<Logger>(),
  ));

  // Retry Handler
  sl.registerSingleton<RetryHandler>(RetryHandler(
    logger: sl<Logger>(),
    config: RetryConfig.sync,
  ));

  // Sync Scheduler
  sl.registerSingleton<SyncScheduler>(SyncScheduler(
    logger: sl<Logger>(),
    config: const SyncScheduleConfig(),
  ));

  // Sync Executor
  sl.registerLazySingleton<SyncExecutor>(() => SyncExecutor(
    dio: sl<Dio>(),
    syncDao: sl<SyncDao>(),
    logger: sl<SyncLogger>(),
    config: const SyncExecutorConfig(),
  ));

  // Sync Service
  sl.registerSingleton<SyncService>(SyncService(
    syncDao: sl<SyncDao>(),
    connectivityService: sl<ConnectivityService>(),
    executor: sl<SyncExecutor>(),
    scheduler: sl<SyncScheduler>(),
    retryHandler: sl<RetryHandler>(),
    logger: sl<SyncLogger>(),
    config: const SyncConfig(),
  ));

  // Sync Manager (main entry point)
  sl.registerSingleton<SyncManager>(SyncManager(
    syncService: sl<SyncService>(),
    logger: sl<SyncLogger>(),
  ));

  // ========== DATA SOURCES ==========

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(
    apiService: sl<ApiService>(),
  ));

  // Transaction
  sl.registerLazySingleton<TransactionLocalDataSource>(() => TransactionLocalDataSourceImpl(
    database: sl<AppDatabase>(),
  ));
  sl.registerLazySingleton<TransactionRemoteDataSource>(() => TransactionRemoteDataSourceImpl(
    apiService: sl<ApiService>(),
  ));

  // Wallet
  sl.registerLazySingleton<WalletLocalDataSource>(() => WalletLocalDataSourceImpl(
    database: sl<AppDatabase>(),
  ));
  sl.registerLazySingleton<WalletRemoteDataSource>(() => WalletRemoteDataSourceImpl(
    apiService: sl<ApiService>(),
  ));

  // Category
  sl.registerLazySingleton<CategoryRemoteDataSource>(() => CategoryRemoteDataSourceImpl(
    apiService: sl<ApiService>(),
  ));

  // Budget
  sl.registerLazySingleton<BudgetRemoteDataSource>(() => BudgetRemoteDataSourceImpl(
    apiService: sl<ApiService>(),
  ));

  // Book
  sl.registerLazySingleton<BookRemoteDataSource>(() => BookRemoteDataSourceImpl(
    apiService: sl<ApiService>(),
  ));

  // Subscription
  sl.registerLazySingleton<SubscriptionRemoteDataSource>(() => SubscriptionRemoteDataSourceImpl(
    apiService: sl<ApiService>(),
  ));

  // Recurring
  sl.registerLazySingleton<RecurringRemoteDataSource>(() => RecurringRemoteDataSourceImpl(
    apiService: sl<ApiService>(),
  ));

  // ========== REPOSITORIES ==========

  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
    remoteDataSource: sl<AuthRemoteDataSource>(),
  ));

  sl.registerLazySingleton<TransactionRepository>(() => TransactionRepositoryImpl(
    remoteDataSource: sl<TransactionRemoteDataSource>(),
    localDataSource: sl<TransactionLocalDataSource>(),
    syncManager: sl<SyncManager>(),
  ));

  sl.registerLazySingleton<WalletRepository>(() => WalletRepositoryImpl(
    remoteDataSource: sl<WalletRemoteDataSource>(),
    localDataSource: sl<WalletLocalDataSource>(),
  ));

  sl.registerLazySingleton<CategoryRepository>(() => CategoryRepositoryImpl(
    remoteDataSource: sl<CategoryRemoteDataSource>(),
  ));

  sl.registerLazySingleton<BudgetRepository>(() => BudgetRepositoryImpl(
    remoteDataSource: sl<BudgetRemoteDataSource>(),
  ));

  sl.registerLazySingleton<BookRepository>(() => BookRepositoryImpl(
    remoteDataSource: sl<BookRemoteDataSource>(),
  ));

  sl.registerLazySingleton<SubscriptionRepository>(() => SubscriptionRepositoryImpl(
    remoteDataSource: sl<SubscriptionRemoteDataSource>(),
  ));

  sl.registerLazySingleton<RecurringRepository>(() => RecurringRepositoryImpl(
    remoteDataSource: sl<RecurringRemoteDataSource>(),
  ));

  // ========== CUBITS ==========

  sl.registerFactory<AuthCubit>(() => AuthCubit(
    repository: sl<AuthRepository>(),
  ));

  sl.registerFactory<TransactionCubit>(() => TransactionCubit(
    repository: sl<TransactionRepository>(),
  ));

  sl.registerFactory<WalletCubit>(() => WalletCubit(
    repository: sl<WalletRepository>(),
  ));

  sl.registerFactory<CategoryCubit>(() => CategoryCubit(
    repository: sl<CategoryRepository>(),
  ));

  sl.registerFactory<BudgetCubit>(() => BudgetCubit(
    repository: sl<BudgetRepository>(),
  ));

  sl.registerFactory<BookCubit>(() => BookCubit(
    repository: sl<BookRepository>(),
  ));

  sl.registerFactory<SubscriptionCubit>(() => SubscriptionCubit(
    repository: sl<SubscriptionRepository>(),
  ));

  sl.registerFactory<RecurringCubit>(() => RecurringCubit(
    repository: sl<RecurringRepository>(),
  ));

  // ========== INITIALIZE SYNC ==========
  // Note: SyncManager and SyncService initialization happens when needed
}

// ========== HELPER FUNCTIONS ==========

Dio _createDio() {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  // Add interceptors for auth, logging, etc.
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      // Add auth token if available
      final token = sl<SharedPreferences>().getString('auth_token');
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      sl<Logger>().d('API Request: ${options.method} ${options.uri}');
      handler.next(options);
    },
    onResponse: (response, handler) {
      sl<Logger>().d('API Response: ${response.statusCode} ${response.requestOptions.uri}');
      handler.next(response);
    },
    onError: (error, handler) {
      sl<Logger>().e('API Error: ${error.message}', error);
      handler.next(error);
    },
  ));

  return dio;
}