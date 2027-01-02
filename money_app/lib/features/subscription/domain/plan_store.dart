/// Cửa hàng ứng dụng, nơi thu tiền gói. Tách khỏi plugin để test được phần xử lý lần mua.
abstract class PlanStore {
  /// App chỉ bán qua Google Play; iPhone chờ làm phần của Apple, web không được bán ở đây.
  bool get isSupported;

  Stream<List<StoreReceipt>> get receipts;

  /// Giá đúng theo nước và loại tiền của người mua, khoá là mã gói. Gói cửa hàng không có thì vắng mặt.
  Future<Map<String, String>> prices(Set<String> productIds);

  /// Mở màn trả tiền. Kết quả về sau qua [receipts].
  ///
  /// [replacing] là mã gói đang dùng khi khách đổi gói: cửa hàng thu đủ tiền gói mới ngay, cộng phần còn lại của gói cũ
  /// vào hạn dùng, và thôi thu gói cũ. Không thấy gói cũ thì ném [PlanNotOwnedException], đừng bán như gói mới: khách bị
  /// thu tiền cả hai gói.
  Future<void> buy(String productId, {required String accountId, String? replacing});

  /// Hỏi lại các gói đã mua. Kết quả về qua [receipts], danh sách rỗng là không có gói nào.
  Future<void> restore();
}

/// Gói đang dùng không nằm trong tài khoản cửa hàng trên máy này, thường là mua bằng tài khoản Google khác.
class PlanNotOwnedException implements Exception {}

enum StoreReceiptStatus { paid, pending, canceled, alreadyOwned, failed }

class StoreReceipt {
  final StoreReceiptStatus status;

  /// Mã mua hàng để server hỏi lại Google; rỗng khi không mua được.
  final String token;

  /// Báo cửa hàng là gói đã giao. Chỉ gọi khi server đã mở gói.
  final Future<void> Function() complete;

  const StoreReceipt(this.status, {this.token = '', this.complete = _nothing});

  static Future<void> _nothing() async {}
}
