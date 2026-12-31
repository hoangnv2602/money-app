import '../errors/app_exception.dart';
import 'dao/sync_dao.dart';

/// Ghi thẳng lên server khi có mạng, và chỉ xếp hàng khi không tới được server.
///
/// Khác tạo/xoá giao dịch, ví và ngân sách (luôn xếp hàng): danh mục, nhắc nhở, định kỳ,
/// chuyển tiền, sửa ví và sửa ngân sách có thể bị server từ chối ("danh mục đang được dùng"). Xếp hàng cả lúc có mạng
/// thì người dùng tưởng đã xong, còn lời từ chối thì không ai thấy.
class OfflineWriter {
  final SyncDao _outbox;
  final Future<void> Function() _flush;

  OfflineWriter(this._outbox, this._flush);

  Future<T> write<T>({
    required String entityType,
    required String entityId,
    required SyncActionType action,
    Map<String, dynamic> payload = const {},
    required Future<T> Function() online,
    required Future<T> Function() offline,
  }) async {
    await flush();

    // Còn thao tác cũ của chính bản ghi này đang chờ thì phải xếp sau nó: gửi thẳng lúc
    // này là sửa một bản ghi mà server chưa hề biết tới.
    if (!await _outbox.hasQueued(entityType, entityId)) {
      try {
        return await online();
      } on AppException catch (e) {
        if (!e.isOffline) rethrow;
      }
    }

    final result = await offline();
    await _outbox.queueForSync(
      entityType: entityType,
      entityId: entityId,
      actionType: action,
      payload: payload,
    );
    return result;
  }

  Future<bool> hasQueued(String entityType, String entityId) =>
      _outbox.hasQueued(entityType, entityId);

  /// Còn thao tác nào đang chờ mà có nhắc tới bản ghi [id] không, kể cả của bản ghi khác.
  Future<bool> hasPendingMention(String id) => _outbox.hasQueuedMention(id);

  /// Gửi nốt những gì đang chờ, để lượt đọc ngay sau đó thấy đủ. Phải đợi cả thao tác đang gửi
  /// dở: bỏ qua nó thì danh sách tải về ngay sau là bản cũ.
  Future<void> flush() async {
    if (!await _outbox.hasUnsent()) return;
    try {
      await _flush();
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
    }
  }
}
