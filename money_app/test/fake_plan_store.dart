import 'dart:async';

import 'package:money_app/core/network/api_service.dart';
import 'package:money_app/features/auth/domain/entities/user.dart';
import 'package:money_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:money_app/features/subscription/domain/plan_store.dart';

class FakePlanStore implements PlanStore {
  @override
  bool isSupported = true;

  final controller = StreamController<List<StoreReceipt>>.broadcast();
  Map<String, String> listed = {};
  final bought = <(String, String)>[];
  final replaced = <String>[];
  Object? buyError;
  int restores = 0;

  @override
  Stream<List<StoreReceipt>> get receipts => controller.stream;

  @override
  Future<Map<String, String>> prices(Set<String> productIds) async => {
        for (final MapEntry(:key, :value) in listed.entries)
          if (productIds.contains(key)) key: value,
      };

  @override
  Future<void> buy(String productId, {required String accountId, String? replacing}) async {
    if (buyError case final error?) throw error;
    bought.add((productId, accountId));
    if (replacing != null) replaced.add(replacing);
  }

  @override
  Future<void> restore() async => restores++;
}

class FakeSignedInUser implements AuthRepository {
  @override
  Future<User?> getCachedUser() async => const User(id: 'khach-1', email: 'a@b.c', name: 'A');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Trả hạn mức gói, đủ cho `PlanLimitsStore`.
class FakeLimitsApi implements ApiService {
  int calls = 0;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls++;
    throw StateError('không có mạng');
  }
}
