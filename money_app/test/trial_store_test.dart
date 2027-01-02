import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/subscription/data/trial_store.dart';
import 'package:money_app/features/subscription/domain/plan_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('bản build thường không có cửa hàng giả', () => expect(TrialStore.isEnabled, isFalse));

  test('khôi phục chỉ trả lại lần mua còn hạn', () async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final (left, count) in [(60, 1), (-60, 0)]) {
      SharedPreferences.setMockInitialValues({'trial_store_token': 'thu|m|k|${now + left}|$now'});
      final store = TrialStore(await SharedPreferences.getInstance());
      final next = store.receipts.first;
      await store.restore();
      final receipts = await next;
      expect(receipts.length, count);
      expect(receipts.every((r) => r.status == StoreReceiptStatus.paid), isTrue);
    }
  });
}
