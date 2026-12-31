import '../../../core/di/injection.dart';
import '../../../core/plan/plan_limits.dart';
import '../../../core/utils/app_log.dart';
import 'repositories/wallet_repository.dart';

/// Số ví tối đa nếu đã dùng hết hạn mức, null nếu còn tạo được.
///
/// Trả lời hai lượt: theo hạn mức lưu trong máy, rồi theo server. Chỉ đợi server thì mạng chập
/// chờn là người dùng kịp bấm Lưu trước khi có câu trả lời.
Stream<int?> watchWalletLimit() async* {
  final store = sl<PlanLimitsStore>();
  yield await _reached(store.current);
  yield await _reached(await store.refresh());
}

Future<int?> _reached(PlanLimits limits) async {
  final max = limits.maxWallets;
  if (max == null) return null;
  try {
    final own = (await sl<WalletRepository>().getWallets()).where((w) => !w.isShared);
    return own.length >= max ? max : null;
  } catch (e) {
    // Máy chưa có ví nào và cũng không có mạng: chưa có gì để tính là vượt.
    AppLog.info('Chưa đếm được số ví: $e');
    return null;
  }
}
