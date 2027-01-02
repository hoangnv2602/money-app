import '../entities/bank_item.dart';
import '../entities/bank_link.dart';

abstract class BankInboxRepository {
  /// Chỉ Android cho app đọc thông báo của app khác.
  bool get canReadNotifications;

  /// Bắn khi máy vừa đọc thêm được một thông báo.
  Stream<void> get notificationChanges;

  Future<List<BankItem>> getLinkedItems();
  Future<List<BankItem>> getNotifiedItems();

  /// Ghi xong hoặc bỏ qua: không hiện lại nữa.
  Future<void> markHandled(BankItem item);

  /// Người dùng đã bật **và** Android đã cho phép.
  Future<bool> isReadingNotifications();

  /// Bật mà Android chưa cho phép thì mở màn cấp quyền của hệ thống.
  Future<void> startReadingNotifications();
  Future<void> stopReadingNotifications();

  Future<List<BankLink>> getLinks();
  Future<BankLink> connect(String walletId);
  Future<void> disconnect(String walletId);
}
