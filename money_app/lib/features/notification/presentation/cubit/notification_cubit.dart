import 'package:equatable/equatable.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

part 'notification_state.dart';

/// Dùng chung một bản cho số trên cái chuông ở Tổng quan và màn danh sách.
class NotificationCubit extends SafeCubit<NotificationState> {
  final NotificationRepository _repository;

  NotificationCubit(this._repository) : super(const NotificationState());

  /// Câu trả lời cũ về trễ thì bỏ, không thì thông báo vừa đọc hiện lại là chưa đọc, hay người vừa đăng nhập
  /// thấy thông báo của người trước.
  int _turn = 0;

  Future<void> load() async {
    final turn = ++_turn;
    try {
      // Hiện bản trong máy trước, đừng bắt người dùng chờ mạng.
      if (state.items == null) {
        final saved = await _repository.getSavedNotifications();
        if (turn == _turn && saved != null) emit(NotificationState(items: saved));
      }
      final items = await _repository.getNotifications();
      if (turn == _turn) emit(NotificationState(items: items));
    } catch (e) {
      AppLog.info('Chưa tải được danh sách thông báo: ${AppException.from(e).message}');
      if (turn == _turn) emit(NotificationState(items: state.items, failed: true));
    }
  }

  Future<void> markAllRead() async {
    final items = state.items;
    if (items == null || state.unreadCount == 0) return;

    _turn++;
    emit(NotificationState(items: [for (final n in items) n.asRead()]));
    try {
      await _repository.markRead(items);
      // Lượt tải đang dở vừa bị bỏ ở trên có thể mang theo thông báo mới.
      await load();
    } catch (e) {
      // Không báo lỗi: lần tải sau số trên chuông hiện lại, mở ra xem là gửi lại.
      AppLog.info('Chưa đánh dấu được thông báo đã đọc: ${AppException.from(e).message}');
    }
  }

  void clear() {
    _turn++;
    emit(const NotificationState());
  }
}
