import 'package:equatable/equatable.dart';

import '../../../../core/utils/calendar_date.dart';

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

  /// Chỉ gom giao dịch của ví này; null = mọi ví của mình.
  final String? walletId;

  const Event({
    required this.id,
    required this.name,
    required this.startDate,
    this.endDate,
    this.walletId,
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startDate': CalendarDate.toWire(startDate),
        'endDate': endDate == null ? null : CalendarDate.toWire(endDate!),
        'walletId': walletId,
      };

  bool isFinished(DateTime now) => endDate != null && CalendarDate.dayOf(now).isAfter(endDate!);

  bool accepts(String walletId) => this.walletId == null || this.walletId == walletId;

  @override
  List<Object?> get props => [id, name, startDate, endDate, walletId];
}
