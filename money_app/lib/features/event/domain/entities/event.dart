import 'package:equatable/equatable.dart';

import '../../../../core/utils/calendar_date.dart';
import '../../../wallet/domain/entities/wallet.dart';

/// Sự kiện gom giao dịch của một dịp riêng (chuyến đi, đám cưới).
///
/// Không mang tổng đã tiêu: tính từ giao dịch bằng `FinanceService.eventTotals`.
class Event extends Equatable {
  final String id;
  final String name;

  /// Ngày lịch.
  final DateTime startDate;

  /// Ngày cuối (bao gồm); null = chưa biết khi nào xong.
  final DateTime? endDate;

  /// Chỉ gom giao dịch của ví này, ai dùng chung ví cũng thấy; null = mọi ví của mình, chỉ mình thấy.
  final String? walletId;

  /// Chủ sự kiện khi đây là sự kiện của ví người khác chia sẻ; null = của mình.
  final String? ownerName;

  const Event({
    required this.id,
    required this.name,
    required this.startDate,
    this.endDate,
    this.walletId,
    this.ownerName,
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        name: json['name'] as String,
        startDate: CalendarDate.parse(json['startDate'] as String),
        endDate: switch (json['endDate']) {
          final String date => CalendarDate.parse(date),
          _ => null,
        },
        walletId: json['walletId'] as String?,
        ownerName: json['ownerName'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startDate': CalendarDate.toWire(startDate),
        'endDate': endDate == null ? null : CalendarDate.toWire(endDate!),
        'walletId': walletId,
        'ownerName': ownerName,
      };

  bool isFinished(DateTime now) => endDate != null && CalendarDate.dayOf(now).isAfter(endDate!);

  /// Sự kiện của người khác: chỉ xem và ghi vào, không sửa xoá được.
  bool get isShared => ownerName != null;

  /// Ghi vào ví này thì gắn được sự kiện không. Sự kiện cho mọi ví của mình không gồm ví người khác chia sẻ.
  bool accepts(Wallet wallet) => walletId == null ? !wallet.isShared : walletId == wallet.id;

  @override
  List<Object?> get props => [id, name, startDate, endDate, walletId, ownerName];
}
