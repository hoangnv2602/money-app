import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sheet_header.dart';
import '../domain/plan_store.dart';

/// Cửa hàng giả để xem luồng mua khi chưa có Play Console, chỉ có trong bản build kèm `--dart-define=FAKE_STORE=true`.
/// Server phải bật `GooglePlay__FakeStore`. Dạng mã mua hàng: xem `FakeGooglePlayClient` bên API.
class TrialStore implements PlanStore {
  static const isEnabled = bool.fromEnvironment('FAKE_STORE');
  static const _key = 'trial_store_token';

  final SharedPreferences _prefs;
  final _receipts = StreamController<List<StoreReceipt>>.broadcast();

  TrialStore(this._prefs);

  @override
  bool get isSupported => true;

  @override
  Stream<List<StoreReceipt>> get receipts => _receipts.stream;

  @override
  Future<Map<String, String>> prices(Set<String> productIds) async =>
      {for (final id in productIds) id: _price(id)};

  static String _price(String id) => id.contains('year') ? '390.000 ₫' : '49.000 ₫';

  @override
  Future<void> buy(String productId, {required String accountId}) async {
    final choice = await showModalBottomSheet<TrialChoice>(
      context: AppRouter.rootContext!,
      isScrollControlled: true,
      builder: (_) => TrialPaymentSheet(price: _price(productId)),
    );

    final now = DateTime.now();
    final length = Duration(days: productId.contains('year') ? 365 : 30);
    Future<StoreReceipt> pay(StoreReceiptStatus status, {required Duration lasts, Duration wait = Duration.zero}) async {
      final token = ['thu', productId, accountId, _seconds(now.add(lasts)), _seconds(now.add(wait))].join('|');
      await _prefs.setString(_key, token);
      return StoreReceipt(status, token: token);
    }

    _receipts.add([
      switch (choice) {
        TrialChoice.success => await pay(StoreReceiptStatus.paid, lasts: length),
        TrialChoice.shortLived =>
          await pay(StoreReceiptStatus.paid, lasts: const Duration(minutes: 2)),
        TrialChoice.pending => await pay(
            StoreReceiptStatus.pending,
            lasts: length,
            wait: const Duration(minutes: 1),
          ),
        TrialChoice.failed => const StoreReceipt(StoreReceiptStatus.failed),
        null => const StoreReceipt(StoreReceiptStatus.canceled),
      },
    ]);
  }

  @override
  Future<void> restore() async {
    final token = _prefs.getString(_key);
    final isValid = token != null && int.parse(token.split('|')[3]) > int.parse(_seconds(DateTime.now()));
    _receipts.add([if (isValid) StoreReceipt(StoreReceiptStatus.paid, token: token)]);
  }

  static String _seconds(DateTime time) => '${time.millisecondsSinceEpoch ~/ 1000}';
}

enum TrialChoice { success, shortLived, pending, failed }

class TrialPaymentSheet extends StatelessWidget {
  final String price;

  const TrialPaymentSheet({super.key, required this.price});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHeader('Thanh toán giả'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Chỉ có ở bản thử, không trừ tiền. Giá $price. Chọn kết quả muốn xem:',
                style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textSecondary),
              ),
            ),
            _option(context, TrialChoice.success, 'Thanh toán thành công'),
            _option(context, TrialChoice.shortLived, 'Thành công, gói hết hạn sau 2 phút'),
            _option(context, TrialChoice.pending, 'Chờ thanh toán, 1 phút sau mới xong'),
            _option(context, TrialChoice.failed, 'Thanh toán bị lỗi'),
            _option(context, null, 'Khách bấm huỷ'),
            const SizedBox(height: 8),
          ],
        ),
      );

  Widget _option(BuildContext context, TrialChoice? choice, String label) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pop(context, choice),
      );
}
