part of 'notification_cubit.dart';

class NotificationState extends Equatable {
  /// Null là chưa tải được lần nào.
  final List<AppNotification>? items;
  final bool failed;

  const NotificationState({this.items, this.failed = false});

  int get unreadCount => items?.where((n) => !n.isRead).length ?? 0;

  @override
  List<Object?> get props => [items, failed];
}
