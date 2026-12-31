import '../../../../core/utils/calendar_date.dart';

/// Trùng với `CreateEventRequest` bên api/src/DDD.Application.Contracts/Events/.
class CreateEventRequest {
  final String? id;
  final String name;
  final DateTime startDate;
  final DateTime? endDate;

  /// Null = mọi ví của mình.
  final String? walletId;

  const CreateEventRequest({
    this.id,
    required this.name,
    required this.startDate,
    this.endDate,
    this.walletId,
  });

  CreateEventRequest withId(String id) => CreateEventRequest(
        id: id,
        name: name,
        startDate: startDate,
        endDate: endDate,
        walletId: walletId,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'startDate': CalendarDate.toWire(startDate),
        if (endDate != null) 'endDate': CalendarDate.toWire(endDate!),
        if (walletId != null) 'walletId': walletId,
      };
}
