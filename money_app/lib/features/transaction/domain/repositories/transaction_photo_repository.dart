import 'dart:typed_data';

/// Ảnh đính kèm của giao dịch. Thêm và xoá được cả lúc không có mạng, gửi lên sau.
abstract class TransactionPhotoRepository {
  /// Cùng con số với `TransactionPhotoService` bên api/.
  static const int maxPhotos = 5;
  static const int maxBytes = 5 * 1024 * 1024;

  Future<List<String>> idsOf(String transactionId);

  Future<void> add(String transactionId, Uint8List bytes);

  Future<void> remove(String transactionId, String photoId);

  /// Lấy từ máy, chưa có thì tải về rồi giữ lại.
  Future<Uint8List> load(String transactionId, String photoId);
}
