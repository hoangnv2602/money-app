import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/recurring_transaction/domain/requests/create_recurring_transaction_request.dart';
import 'package:money_app/features/reminder/domain/requests/create_reminder_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';

/// Postgres lưu `timestamp with time zone` và Npgsql từ chối `DateTime` có
/// `Kind=Unspecified`: gửi giờ địa phương là API nổ DbUpdateException ngay khi lưu, với
/// thông điệp "An error occurred while saving the entity changes".
///
/// Chuyện này đã xảy ra thật ở màn chuyển tiền — ngày lấy thẳng từ `DateTime.now()` nên
/// **mọi** lần chuyển tiền đều hỏng. Vì vậy `toJson` phải tự quy về UTC, không tin chỗ gọi.
void main() {
  /// Giờ địa phương, đúng thứ các màn hình đang truyền vào.
  final local = DateTime(2026, 8, 22, 17, 30);

  void expectUtc(Object? value, String field) {
    expect(value, isA<String>(), reason: '$field phải là chuỗi ISO');
    expect(value as String, endsWith('Z'),
        reason: '$field gửi đi không phải UTC — API sẽ từ chối lúc lưu');
  }

  test('chuyển tiền gửi mốc thời gian UTC dù nhận vào giờ địa phương', () {
    final json = CreateTransferRequest(
      fromWalletId: 'w-1',
      toWalletId: 'w-2',
      amount: 100000,
      transactionDate: local,
    ).toJson();

    expectUtc(json['transactionDate'], 'transactionDate');
  });

  test('tạo giao dịch gửi mốc thời gian UTC', () {
    final json = CreateTransactionRequest(
      walletId: 'w-1',
      categoryId: 'c-1',
      description: 'Ăn trưa',
      amount: 50000,
      transactionType: 2,
      transactionDate: local,
    ).toJson();

    expectUtc(json['transactionDate'], 'transactionDate');
  });

  test('sửa giao dịch gửi mốc thời gian UTC', () {
    final json = UpdateTransactionRequest(transactionDate: local).toJson();

    expectUtc(json['transactionDate'], 'transactionDate');
  });

  test('mục tiêu, nhắc nhở và định kỳ cũng gửi UTC', () {
    // Mục tiêu không có request riêng — một ví tiết kiệm đặt TargetAmount/TargetDate
    // CHÍNH LÀ mục tiêu, xem CreateWalletRequest.
    expectUtc(
      CreateWalletRequest(name: 'Mua xe', walletType: 4, targetAmount: 1, targetDate: local)
          .toJson()['targetDate'],
      'targetDate',
    );
    expectUtc(
      CreateReminderRequest(title: 'Đóng tiền nhà', remindAt: local)
          .toJson()['remindAt'],
      'remindAt',
    );

    final recurring = CreateRecurringTransactionRequest(
      categoryId: 'c-1',
      description: 'Tiền nhà',
      amount: 1,
      transactionType: 2,
      startDate: local,
      endDate: local,
    ).toJson();
    expectUtc(recurring['startDate'], 'startDate');
    expectUtc(recurring['endDate'], 'endDate');
  });

  test('mốc đã là UTC thì giữ nguyên thời điểm', () {
    final utc = DateTime.utc(2026, 8, 22, 10);

    final json = CreateTransferRequest(
      fromWalletId: 'w-1',
      toWalletId: 'w-2',
      amount: 1,
      transactionDate: utc,
    ).toJson();

    expect(json['transactionDate'], utc.toIso8601String());
  });

  test('giờ địa phương được quy đổi chứ không bị cắt cụt hậu tố', () {
    final json = CreateTransferRequest(
      fromWalletId: 'w-1',
      toWalletId: 'w-2',
      amount: 1,
      transactionDate: local,
    ).toJson();

    expect(
      DateTime.parse(json['transactionDate'] as String),
      local.toUtc(),
      reason: 'phải là cùng một thời điểm, chỉ khác cách biểu diễn',
    );
  });
}
