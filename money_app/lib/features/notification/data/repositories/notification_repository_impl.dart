import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/sync/record_cache.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  static const _type = 'notification';

  final ApiService _api;
  final RecordCache _cache;

  NotificationRepositoryImpl(this._api, this._cache);

  @override
  Future<List<AppNotification>?> getSavedNotifications() async =>
      (await _cache.readKnown(_type))?.map(AppNotification.fromJson).toList()
        ?..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<List<AppNotification>> getNotifications() async {
    try {
      final response = await _api.get('/notifications');
      final items = [
        for (final json in response.data as List<dynamic>)
          AppNotification.fromJson(json as Map<String, dynamic>),
      ];
      await _cache.replaceAll(_type, items.map((n) => n.toJson()));
      return items;
    } on AppException catch (e) {
      if (!e.isOffline) rethrow;
      final saved = await getSavedNotifications();
      if (saved == null) rethrow;
      return saved;
    }
  }

  @override
  Future<void> markRead(List<AppNotification> shown) async {
    if (shown.isEmpty) return;
    final newest = shown.map((n) => n.createdAt).reduce((a, b) => a.isAfter(b) ? a : b);
    await _api.put('/notifications/read', data: {'upTo': newest.toUtc().toIso8601String()});
    await _cache.replaceAll(_type, shown.map((n) => n.asRead().toJson()));
  }
}
