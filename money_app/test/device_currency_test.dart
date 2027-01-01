import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/utils/device_currency.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';

void main() {
  test('đoán loại tiền theo nước cài trên máy', () {
    final cases = {
      const Locale('vi'): 'VND',
      const Locale('en'): 'USD',
      const Locale('vi', 'VN'): 'VND',
      // Người Việt ở Mỹ vẫn tiêu đô la.
      const Locale('vi', 'US'): 'USD',
      const Locale('de', 'DE'): 'EUR',
      const Locale('ja', 'JP'): 'JPY',
      // Chưa hỗ trợ tiền Peru.
      const Locale('es', 'PE'): 'PEN',
      const Locale('es', 'EC'): 'USD',
    };
    cases.forEach((locale, code) => expect(DeviceCurrency.of(locale), code, reason: '$locale'));
  });

  test('hạn của mục tiêu gửi đi đúng ngày đã chọn, không lùi theo múi giờ', () {
    final day = DateTime(2027, 6, 30);
    final created = CreateWalletRequest(name: 'Xe', walletType: 5, targetDate: day).toJson();
    final updated = UpdateWalletRequest(targetDate: day).toJson();
    final cleared = UpdateWalletRequest(targetDate: UpdateWalletRequest.clearTargetDate).toJson();

    expect(created['targetDate'], '2027-06-30T00:00:00.000Z');
    expect(updated['targetDate'], '2027-06-30T00:00:00.000Z');
    expect(cleared['targetDate'], '0001-01-01T00:00:00.000Z');
  });
}
