import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/push/push_notification_service.dart';

void main() {
  test('bấm thông báo thì mở đúng màn', () {
    String? route(String type) =>
        PushNotificationService.routeOf({'type': type, 'relatedId': 'abc-1'});

    expect(route('shared_wallet'), '/transactions?walletId=abc-1');
    expect(route('wallet_invitation'), '/wallet-invitations');
    expect(route('own_activity'), '/transactions');
    expect(route('budget'), '/budgets');
    expect(route('reminder'), '/reminders');
    expect(route('loại chưa biết'), isNull);
  });
}
