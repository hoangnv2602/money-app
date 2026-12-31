import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';

/// Chế độ du lịch: giao dịch mới tự vào sự kiện đang bật. State là id của sự kiện đó, null
/// là đang tắt.
///
/// Lưu theo máy chứ không theo tài khoản: người đi chơi cầm máy này, máy ở nhà vẫn ghi
/// khoản sinh hoạt bình thường.
class TravelModeCubit extends SafeCubit<String?> {
  final SharedPreferences _prefs;
  final EventRepository _events;

  TravelModeCubit(this._prefs, this._events) : super(_prefs.getString(StorageKeys.travelEventId));

  Future<void> start(String eventId) async {
    await _prefs.setString(StorageKeys.travelEventId, eventId);
    emit(eventId);
  }

  Future<void> stop() async {
    await _prefs.remove(StorageKeys.travelEventId);
    emit(null);
  }

  /// Sự kiện đang bật. Tự tắt khi nó đã kết thúc hoặc bị xoá ở máy khác: quên tắt là khoản
  /// chi hằng ngày cứ lẫn vào chuyến đi.
  Future<Event?> activeEvent() async {
    final id = state;
    if (id == null) return null;

    final event = (await _events.getLocalEvents()).where((e) => e.id == id).firstOrNull;
    if (event != null && !event.isFinished(DateTime.now())) return event;

    await stop();
    return null;
  }
}
