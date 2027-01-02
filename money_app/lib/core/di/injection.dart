import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../locale/app_text.dart';
import '../locale/locale_cubit.dart';
import '../push/push_notification_service.dart';
import '../settings/theme_mode_cubit.dart';
import '../settings/overview_display_mode_cubit.dart';
import '../settings/month_start_cubit.dart';
import '../settings/week_start_cubit.dart';
import '../settings/money_format_cubit.dart';
import '../settings/date_format_cubit.dart';
import '../../features/assistant/data/datasources/assistant_remote_datasource.dart';
import '../../features/assistant/data/repositories/assistant_repository_impl.dart';
import '../../features/assistant/domain/repositories/assistant_repository.dart';
import '../../features/assistant/presentation/cubit/assistant_cubit.dart';
import '../../features/assistant/presentation/cubit/assistant_status_cubit.dart';
import '../../features/bank_inbox/data/datasources/bank_link_remote_datasource.dart';
import '../../features/bank_inbox/data/datasources/bank_notification_datasource.dart';
import '../../features/bank_inbox/data/repositories/bank_inbox_repository_impl.dart';
import '../../features/bank_inbox/domain/repositories/bank_inbox_repository.dart';
import '../../features/bank_inbox/presentation/cubit/bank_inbox_cubit.dart';
import '../../features/bank_inbox/presentation/cubit/bank_link_cubit.dart';
import '../../features/app_lock/data/app_lock_store.dart';
import '../../features/app_lock/data/biometric_auth.dart';
import '../../features/app_lock/presentation/cubit/app_lock_cubit.dart';
import '../../features/wallet_share/data/datasources/wallet_share_remote_datasource.dart';
import '../../features/wallet_share/data/repositories/wallet_share_repository_impl.dart';
import '../../features/wallet_share/domain/repositories/wallet_share_repository.dart';
import '../../features/wallet_share/presentation/cubit/wallet_invitation_cubit.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/budget/data/datasources/budget_remote_datasource.dart';
import '../../features/device/data/datasources/device_remote_datasource.dart';
import '../../features/device/data/repositories/device_repository_impl.dart';
import '../../features/device/domain/repositories/device_repository.dart';
import '../../features/device/presentation/cubit/device_cubit.dart';
import '../../features/event/data/datasources/event_remote_datasource.dart';
import '../../features/event/data/repositories/event_repository_impl.dart';
import '../../features/event/domain/repositories/event_repository.dart';
import '../../features/event/presentation/cubit/event_cubit.dart';
import '../../features/event/presentation/cubit/travel_mode_cubit.dart';
import '../../features/reminder/data/datasources/reminder_remote_datasource.dart';
import '../../features/reminder/data/repositories/reminder_repository_impl.dart';
import '../../features/reminder/data/services/reminder_notification_scheduler.dart';
import '../../features/reminder/domain/repositories/reminder_repository.dart';
import '../../features/reminder/presentation/cubit/reminder_cubit.dart';
import '../../features/currency/data/datasources/currency_remote_datasource.dart';
import '../../features/currency/data/repositories/currency_repository_impl.dart';
import '../../features/currency/domain/repositories/currency_repository.dart';
import '../../features/home/data/datasources/home_local_datasource.dart';
import '../../features/home/data/datasources/home_remote_datasource.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/budget/data/repositories/budget_repository_impl.dart';
import '../../features/budget/domain/repositories/budget_repository.dart';
import '../../features/budget/presentation/cubit/budget_cubit.dart';
import '../../features/category/domain/services/category_sort.dart';
import '../../features/category/data/datasources/category_remote_datasource.dart';
import '../../features/category/data/repositories/category_repository_impl.dart';
import '../../features/category/domain/repositories/category_repository.dart';
import '../../features/category/presentation/cubit/category_cubit.dart';
import '../../features/recurring_transaction/data/datasources/recurring_transaction_remote_datasource.dart';
import '../../features/recurring_transaction/data/repositories/recurring_transaction_repository_impl.dart';
import '../../features/recurring_transaction/domain/repositories/recurring_transaction_repository.dart';
import '../../features/recurring_transaction/presentation/cubit/recurring_transaction_cubit.dart';
import '../../features/subscription/data/datasources/subscription_remote_datasource.dart';
import '../../features/subscription/data/google_play_store.dart';
import '../../features/subscription/data/repositories/subscription_repository_impl.dart';
import '../../features/subscription/data/trial_store.dart';
import '../../features/subscription/domain/repositories/subscription_repository.dart';
import '../../features/subscription/presentation/cubit/plan_purchase_cubit.dart';
import '../../features/subscription/presentation/cubit/subscription_cubit.dart';
import '../../features/transaction/data/repositories/transaction_photo_repository_impl.dart';
import '../../features/transaction/domain/repositories/transaction_photo_repository.dart';
import '../../features/transaction_import/data/transaction_import_repository_impl.dart';
import '../../features/transaction_import/domain/transaction_import_repository.dart';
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
import '../plan/plan_limits.dart';
import '../network/api_service.dart';
import '../network/server_reachability.dart';
import '../exchange_rate/exchange_rate_service.dart';
import '../sync/dao/sync_dao.dart';
import '../sync/services/connectivity_service.dart';
import '../sync/services/sync_logger.dart';
import '../finance/finance_local_datasource.dart';
import '../../l10n/app_localizations.dart';
import '../finance/finance_service.dart';
import '../home_screen_widget/home_screen_widget.dart';
import '../../features/budget/data/datasources/budget_local_datasource.dart';
import '../../features/category/data/datasources/category_local_datasource.dart';
import '../sync/sync_api.dart';
import '../sync/offline_writer.dart';
import '../../features/notification/data/repositories/notification_repository_impl.dart';
import '../../features/notification/domain/repositories/notification_repository.dart';
import '../../features/notification/presentation/cubit/notification_cubit.dart';
import '../sync/record_cache.dart';
import '../sync/sync_engine.dart';
import '../device/device_identity.dart';
import '../device/device_time_zone.dart';
import '../preferences/last_wallet_store.dart';
import '../database/local_data_owner.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // ========== External Dependencies ==========
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);
  sl.registerLazySingleton<CategorySortStore>(() => CategorySortStore(sl<SharedPreferences>()));
  sl.registerLazySingleton<LastWalletStore>(() => LastWalletStore(sl<SharedPreferences>()));
  // Singleton (không phải factory) — đổi ngôn ngữ phải áp dụng ngay cho mọi màn đang
  // mở, không riêng gì màn Tài khoản nơi đặt nút bấm. Ba cài đặt hiển thị dưới đây
  // cũng vậy: ngày đầu tuần, kiểu số tiền, định dạng ngày.
  sl.registerSingleton<LocaleCubit>(LocaleCubit(sl<SharedPreferences>()));
  sl.registerSingleton<ThemeModeCubit>(ThemeModeCubit(sl<SharedPreferences>()));
  sl.registerSingleton<WeekStartCubit>(WeekStartCubit(sl<SharedPreferences>()));
  sl.registerSingleton<MonthStartCubit>(MonthStartCubit(sl<SharedPreferences>()));
  sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(sl<SharedPreferences>()));
  sl.registerSingleton<DateFormatCubit>(DateFormatCubit(sl<SharedPreferences>()));
  sl.registerSingleton<OverviewDisplayModeCubit>(
    OverviewDisplayModeCubit(sl<SharedPreferences>()),
  );
  // Danh tính thiết bị: luồng đăng nhập cần trước cả khi có token.
  sl.registerLazySingleton<DeviceIdentity>(() => DeviceIdentity(sl<SharedPreferences>()));
  sl.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
  sl.registerSingleton<AppLockCubit>(
    AppLockCubit(AppLockStore(sl<FlutterSecureStorage>()), BiometricAuth()),
  );
  sl.registerSingleton<Connectivity>(Connectivity());

  // ========== Logger ==========
  sl.registerSingleton<Logger>(
    Logger(
      level: Level.debug,
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
      ),
    ),
  );

  // ========== Dio ==========
  sl.registerSingleton<ServerReachability>(ServerReachability(_serverAnswers));
  sl.registerSingleton<Dio>(_createDio());

  // ========== Core Services ==========
  sl.registerSingleton<ApiService>(
    ApiService(
      dio: sl<Dio>(),
      secureStorage: sl<FlutterSecureStorage>(),
      deviceId: () => sl<DeviceIdentity>().deviceId(),
      timeZone: deviceTimeZone,
      language: () => appText.localeName,
    ),
  );
  sl.registerLazySingleton<ExchangeRateService>(() => ExchangeRateService(sl<ApiService>()));

  // ========== Database ==========
  sl.registerSingleton<AppDatabase>(AppDatabase());
  sl.registerSingleton<SyncDao>(SyncDao(sl<AppDatabase>()));

  // ========== SYNC SERVICES ==========

  // Sync Logger (must be registered first)
  sl.registerSingleton<SyncLogger>(
    SyncLogger(logger: sl<Logger>(), prefix: 'Sync'),
  );

  // Connectivity Service
  sl.registerSingleton<ConnectivityService>(
    ConnectivityService(connectivity: sl<Connectivity>(), logger: sl<Logger>()),
  );

  // ========== DATA SOURCES ==========

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<ApiService>(), sl<DeviceIdentity>()),
  );

  // Device
  sl.registerLazySingleton<DeviceRemoteDataSource>(
    () => DeviceRemoteDataSourceImpl(sl<ApiService>(), sl<DeviceIdentity>()),
  );

  // Transaction
  sl.registerLazySingleton<TransactionLocalDataSource>(
    () => TransactionLocalDataSourceImpl(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<TransactionRemoteDataSource>(
    () => TransactionRemoteDataSourceImpl(sl<ApiService>()),
  );

  // Wallet
  sl.registerLazySingleton<WalletLocalDataSource>(
    () => WalletLocalDataSourceImpl(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<WalletRemoteDataSource>(
    () => WalletRemoteDataSourceImpl(sl<ApiService>()),
  );

  // Category
  sl.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSourceImpl(sl<ApiService>()),
  );

  // Budget
  sl.registerLazySingleton<BudgetRemoteDataSource>(
    () => BudgetRemoteDataSourceImpl(sl<ApiService>()),
  );

  // Home (màn hình tổng quan)
  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(sl<ApiService>()),
  );

  sl.registerLazySingleton<ReminderRemoteDataSource>(
    () => ReminderRemoteDataSourceImpl(sl<ApiService>()),
  );

  // Currency (danh sách đơn vị tiền tệ cho phép chọn khi tạo ví)
  sl.registerLazySingleton<CurrencyRemoteDataSource>(
    () => CurrencyRemoteDataSourceImpl(sl<ApiService>()),
  );
  sl.registerLazySingleton<CurrencyRepository>(
    () => CurrencyRepositoryImpl(sl<CurrencyRemoteDataSource>(), sl<RecordCache>()),
  );

  // Subscription
  sl.registerLazySingleton<SubscriptionRemoteDataSource>(
    () => SubscriptionRemoteDataSourceImpl(sl<ApiService>()),
  );

  // Recurring
  sl.registerLazySingleton<RecurringTransactionRemoteDataSource>(
    () => RecurringTransactionRemoteDataSourceImpl(sl<ApiService>()),
  );

  sl.registerLazySingleton<PlanLimitsStore>(
    () => PlanLimitsStore(sl<SharedPreferences>(), sl<ApiService>()),
  );

  // ========== REPOSITORIES ==========

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      secureStorage: sl<FlutterSecureStorage>(),
      localData: LocalDataOwner(
        sl<AppDatabase>(),
        sl<SharedPreferences>(),
        sl<LastWalletStore>(),
        onWiped: () async {
          await sl<AppLockCubit>().disable();
          await sl<PlanLimitsStore>().clear();
          await sl<TravelModeCubit>().stop();
          await sl<HomeScreenWidget>().clear();
          await _forgetUserState();
        },
      ),
      cache: sl<RecordCache>(),
      onSessionEnded: () async {
        await sl<ReminderNotificationScheduler>().cancelAll();
        await sl<AppLockCubit>().disable();
        await sl<HomeScreenWidget>().clear();
        await _forgetUserState();
      },
    ),
  );

  // Số liệu tổng hợp tính tại máy — xem core/finance/.
  sl.registerLazySingleton<FinanceLocalDataSource>(
    () => FinanceLocalDataSourceImpl(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<FinanceService>(
    () => FinanceService(sl<FinanceLocalDataSource>(), sl<AppDatabase>()),
  );

  sl.registerLazySingleton<HomeScreenWidget>(
    () => HomeScreenWidget(
      sl<FinanceService>(),
      NativeWidgetStore(),
      isLocked: () => sl<AppLockCubit>().state.enabled,
      l10n: () => lookupAppLocalizations(sl<LocaleCubit>().state),
    ),
  );

  sl.registerLazySingleton<SyncApi>(() => SyncApiImpl(sl<ApiService>()));
  sl.registerLazySingleton<SyncEngine>(
    () => SyncEngine(sl<AppDatabase>(), sl<SyncDao>(), sl<SyncApi>()),
  );

  sl.registerLazySingleton<TransactionPhotoRepository>(
    () => TransactionPhotoRepositoryImpl(
      sl<AppDatabase>(),
      sl<SyncDao>(),
      sl<SyncApi>(),
      onQueued: () => sl<SyncEngine>().pushPending(),
    ),
  );

  sl.registerLazySingleton<RecordCache>(() => RecordCache(sl<AppDatabase>(), sl<SyncDao>()));
  sl.registerLazySingleton<OfflineWriter>(
    () => OfflineWriter(sl<SyncDao>(), () => sl<SyncEngine>().pushPending()),
  );

  sl.registerLazySingleton<TransactionImportRepository>(
    () => TransactionImportRepositoryImpl(
      database: sl<AppDatabase>(),
      localDataSource: sl<TransactionLocalDataSource>(),
      outbox: sl<SyncDao>(),
      onQueued: () => sl<SyncEngine>().pushPending(),
    ),
  );

  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      remoteDataSource: sl<TransactionRemoteDataSource>(),
      localDataSource: sl<TransactionLocalDataSource>(),
      financeService: sl<FinanceService>(),
      outbox: sl<SyncDao>(),
      // Vừa xếp hàng xong thì thử gửi ngay; không có mạng thì im lặng bỏ qua.
      onQueued: () => sl<SyncEngine>().pushPending(),
    ),
  );

  sl.registerLazySingleton<WalletRepository>(
    () => WalletRepositoryImpl(
      remoteDataSource: sl<WalletRemoteDataSource>(),
      localDataSource: sl<WalletLocalDataSource>(),
      financeService: sl<FinanceService>(),
      outbox: sl<SyncDao>(),
      onQueued: () => sl<SyncEngine>().pushPending(),
    ),
  );

  sl.registerLazySingleton<CategoryLocalDataSource>(
    () => CategoryLocalDataSourceImpl(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(
      sl<CategoryRemoteDataSource>(),
      sl<CategoryLocalDataSource>(),
      sl<OfflineWriter>(),
      sl<RecordCache>(),
      () => sl<SyncEngine>().syncNow(),
    ),
  );

  sl.registerLazySingleton<BudgetLocalDataSource>(
    () => BudgetLocalDataSourceImpl(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<BudgetRepository>(
    () => BudgetRepositoryImpl(
      sl<BudgetRemoteDataSource>(),
      sl<BudgetLocalDataSource>(),
      sl<FinanceService>(),
      sl<SyncDao>(),
      onQueued: () => sl<SyncEngine>().pushPending(),
    ),
  );

  sl.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(sl<SubscriptionRemoteDataSource>(), sl<RecordCache>()),
  );

  sl.registerLazySingleton<RecurringTransactionRepository>(
    () => RecurringTransactionRepositoryImpl(
      sl<RecurringTransactionRemoteDataSource>(),
      sl<WalletLocalDataSource>(),
      sl<CategoryLocalDataSource>(),
      sl<OfflineWriter>(),
      sl<RecordCache>(),
    ),
  );

  sl.registerLazySingleton<WalletShareRemoteDataSource>(
    () => WalletShareRemoteDataSourceImpl(sl<ApiService>()),
  );
  sl.registerLazySingleton<WalletShareRepository>(
    () => WalletShareRepositoryImpl(
      sl<WalletShareRemoteDataSource>(),
      () => sl<SyncEngine>().syncNow(),
    ),
  );

  sl.registerLazySingleton<AssistantRepository>(
    () => AssistantRepositoryImpl(AssistantRemoteDataSourceImpl(sl<ApiService>())),
  );
  sl.registerLazySingleton<BankNotificationDataSource>(BankNotificationDataSource.new);
  sl.registerLazySingleton<BankInboxRepository>(
    () => BankInboxRepositoryImpl(
      BankLinkRemoteDataSourceImpl(sl<ApiService>()),
      sl<BankNotificationDataSource>(),
    ),
  );

  // ========== CUBITS ==========

  // Singleton: nhiều màn cùng ẩn hiện theo một trạng thái.
  sl.registerLazySingleton<AssistantStatusCubit>(
    () => AssistantStatusCubit(sl<AssistantRepository>()),
  );
  sl.registerFactory<AssistantCubit>(() => AssistantCubit(sl<AssistantRepository>()));
  sl.registerLazySingleton<BankInboxCubit>(
    () => BankInboxCubit(sl<BankInboxRepository>(), sl<TransactionRepository>()),
  );
  sl.registerFactory<BankLinkCubit>(() => BankLinkCubit(sl<BankInboxRepository>()));

  // Singleton: dấu báo ở thanh dưới, mục trong tab Tài khoản và màn lời mời cùng một số.
  sl.registerLazySingleton<WalletInvitationCubit>(
    () => WalletInvitationCubit(sl<WalletShareRepository>()),
  );

  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(sl<ApiService>(), sl<RecordCache>()),
  );
  // Singleton: số trên cái chuông ở Tổng quan và màn danh sách cùng một bản.
  sl.registerLazySingleton<NotificationCubit>(
    () => NotificationCubit(sl<NotificationRepository>()),
  );

  sl.registerFactory<AuthCubit>(() => AuthCubit(sl<AuthRepository>()));

  sl.registerFactory<TransactionCubit>(
    () => TransactionCubit(
      sl<TransactionRepository>(),
      localChanges: sl<FinanceService>().watchChanges(),
    ),
  );

  sl.registerFactory<WalletCubit>(
    () => WalletCubit(
      sl<WalletRepository>(),
      localChanges: sl<FinanceService>().watchChanges(),
    ),
  );

  sl.registerFactory<CategoryCubit>(
    () => CategoryCubit(sl<CategoryRepository>()),
  );

  sl.registerFactory<BudgetCubit>(
    () => BudgetCubit(
      sl<BudgetRepository>(),
      localChanges: sl<FinanceService>().watchChanges(),
    ),
  );

  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(
      sl<HomeRemoteDataSource>(),
      HomeLocalDataSource(
        sl<FinanceService>(),
        sl<WalletLocalDataSource>(),
        sl<TransactionLocalDataSource>(),
        sl<CategoryLocalDataSource>(),
      ),
      sl<SyncDao>().hasSynced,
    ),
  );

  sl.registerFactory<HomeCubit>(
    () => HomeCubit(
      sl<HomeRepository>(),
      localChanges: sl<FinanceService>().watchChanges(),
    ),
  );

  sl.registerLazySingleton<DeviceRepository>(
    () => DeviceRepositoryImpl(sl<DeviceRemoteDataSource>()),
  );
  sl.registerFactory<DeviceCubit>(() => DeviceCubit(sl<DeviceRepository>()));

  sl.registerLazySingleton<EventRemoteDataSource>(
    () => EventRemoteDataSourceImpl(sl<ApiService>()),
  );
  sl.registerLazySingleton<EventRepository>(
    () => EventRepositoryImpl(
      sl<EventRemoteDataSource>(),
      sl<OfflineWriter>(),
      sl<RecordCache>(),
      sl<AppDatabase>(),
    ),
  );
  sl.registerLazySingleton<TravelModeCubit>(
    () => TravelModeCubit(sl<SharedPreferences>(), sl<EventRepository>()),
  );
  sl.registerFactory<EventCubit>(() => EventCubit(sl<EventRepository>(), sl<FinanceService>()));

  sl.registerLazySingleton<ReminderRepository>(
    () => ReminderRepositoryImpl(
      sl<ReminderRemoteDataSource>(),
      sl<ReminderNotificationScheduler>(),
      sl<OfflineWriter>(),
      sl<RecordCache>(),
    ),
  );
  sl.registerLazySingleton<ReminderNotificationScheduler>(
    () => ReminderNotificationScheduler(
      LocalReminderAlarms(FlutterLocalNotificationsPlugin()),
      isEnabled: () async => !kIsWeb && !await PushNotificationService.instance.canReceive,
    ),
  );
  sl.registerFactory<ReminderCubit>(
    () => ReminderCubit(sl<ReminderRepository>()),
  );

  sl.registerLazySingleton<PlanPurchaseCubit>(
    () => PlanPurchaseCubit(
      TrialStore.isEnabled ? TrialStore(sl<SharedPreferences>()) : GooglePlayStore(),
      sl<SubscriptionRepository>(),
      sl<AuthRepository>(),
      sl<PlanLimitsStore>(),
      sl<SharedPreferences>(),
    ),
  );
  sl.registerFactory<SubscriptionCubit>(
    () => SubscriptionCubit(sl<SubscriptionRepository>()),
  );

  sl.registerFactory<RecurringTransactionCubit>(
    () => RecurringTransactionCubit(sl<RecurringTransactionRepository>()),
  );

}

// ========== HELPER FUNCTIONS ==========

/// Thông báo ngân hàng và lời đồng ý dùng AI là của người vừa rời đi, không phải của máy.
Future<void> _forgetUserState() async {
  sl<PlanPurchaseCubit>().clear();
  await sl<BankNotificationDataSource>().turnOff();
  sl<BankInboxCubit>().clear();
  sl<NotificationCubit>().clear();
  sl<AssistantStatusCubit>().clear();
}

/// Trả lời gì cũng được, kể cả 404 hay 500: câu hỏi chỉ là có tới được server không.
Future<bool> _serverAnswers() async {
  final api = Uri.parse(sl<ApiService>().baseUrl);
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
    validateStatus: (_) => true,
  ));
  await dio.getUri<void>(api.replace(path: '/health'));
  return true;
}

Dio _createDio() {
  final dio = Dio(
    BaseOptions(
      // Nối được thì nối trong một hai giây; chờ lâu hơn chỉ làm người dùng nhìn vòng quay.
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(sl<ServerReachability>());

  // Add interceptors for auth, logging, etc.
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Token nằm ở FlutterSecureStorage — đúng chỗ AuthRepositoryImpl ghi vào.
        // Trước đây dòng này đọc SharedPreferences, nơi không ai ghi token, nên luôn
        // null: mọi request đi thẳng qua Dio (SyncExecutor) không có header
        // Authorization và bị API trả 401.
        final token = await sl<FlutterSecureStorage>().read(
          key: StorageKeys.authToken,
        );
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        sl<Logger>().d('API Request: ${options.method} ${options.uri}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        sl<Logger>().d(
          'API Response: ${response.statusCode} ${response.requestOptions.uri}',
        );
        handler.next(response);
      },
      onError: (error, handler) {
        sl<Logger>().e('API Error: ${error.message}', error: error);
        handler.next(error);
      },
    ),
  );

  return dio;
}
