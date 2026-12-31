import '../../../../core/utils/calendar_date.dart';

/// Trùng với `UpdateEventRequest` bên api/src/DDD.Application.Contracts/Events/.
///
/// Form luôn gửi đủ các trường, nên ở đây null nghĩa là **bỏ** ngày kết thúc hoặc ví;
/// `toJson` đổi sang giá trị "bỏ" mà API quy ước.
class UpdateEventRequest {
  final String name;
  final DateTime startDate;
  final DateTime? endDate;
  final String? walletId;

  static final DateTime _clearDate = DateTime.utc(1, 1, 1);
  static const String _clearId = '00000000-0000-0000-0000-000000000000';

  const UpdateEventRequest({
    required this.name,
    required this.startDate,
    this.endDate,
    this.walletId,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'startDate': CalendarDate.toWire(startDate),
        'endDate': CalendarDate.toWire(endDate ?? _clearDate),
        'walletId': walletId ?? _clearId,
      };
}
