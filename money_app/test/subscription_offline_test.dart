import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/record_cache.dart';
import 'package:money_app/features/subscription/data/datasources/subscription_remote_datasource.dart';
import 'package:money_app/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:money_app/features/subscription/domain/entities/subscription.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_categories.dart';

class _Remote implements SubscriptionRemoteDataSource {
  Subscription? active;
  bool online = true;

  @override
  Future<Subscription?> getSubscription({String category = SubscriptionCategories.app}) async {
    if (!online) throw const AppException('Mất mạng', isOffline: true);
    return category == SubscriptionCategories.app ? active : null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Subscription _endsIn(Duration left) => Subscription(
      id: 's',
      planId: 'p',
      planName: 'Premium tháng',
      startDate: DateTime.utc(2026),
      endDate: DateTime.now().toUtc().add(left),
      amount: 49000,
      status: 'Active',
    );

void main() {
  late AppDatabase db;
  late _Remote remote;
  late SubscriptionRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    remote = _Remote();
    repository = SubscriptionRepositoryImpl(remote, RecordCache(db, SyncDao(db)));
  });
  tearDown(() => db.close());

  Future<Subscription?> afterGoingOffline(Subscription? active) async {
    remote.active = active;
    await repository.getSubscription();
    remote.online = false;
    return repository.getSubscription();
  }

  test('mất mạng vẫn nhớ gói đang dùng, không lẫn sang loại gói khác', () async {
    expect((await afterGoingOffline(_endsIn(const Duration(days: 9))))?.planName, 'Premium tháng');
    expect(await repository.getSubscription(category: SubscriptionCategories.bankLinking), isNull);
  });

  test('gói đã hết hạn trong lúc mất mạng thì thôi', () async {
    expect(await afterGoingOffline(_endsIn(const Duration(days: -1))), isNull);
  });

  test('gói đã huỷ thì bản lưu cũng mất', () async {
    remote.active = _endsIn(const Duration(days: 9));
    await repository.getSubscription();
    expect(await afterGoingOffline(null), isNull);
  });
}
