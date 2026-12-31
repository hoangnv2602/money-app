import 'package:money_app/core/plan/plan_limits.dart';

class FakePlanLimits implements PlanLimitsStore {
  @override
  PlanLimits current;

  FakePlanLimits(this.current);

  /// Không giới hạn, cho những bài test không nói về hạn mức.
  FakePlanLimits.premium()
      : current = const PlanLimits(maxWallets: null, canCreateExpenseCategory: true);

  @override
  Future<PlanLimits> refresh() async => current;

  @override
  Future<void> clear() async {}
}
