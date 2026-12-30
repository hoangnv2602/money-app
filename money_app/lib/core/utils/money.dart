/// Quy đổi tiền giữa dạng hiển thị và dạng lưu trữ.
///
/// Trong SQLite, tiền lưu bằng **số nguyên phần trăm đơn vị** (10.000 đ -> 1.000.000).
/// Lý do: từ giai đoạn này client tự cộng số liệu, mà cộng vài nghìn giao dịch bằng
/// `double` sẽ trôi dần khỏi con số server tính bằng `decimal(18,2)` — sai lệch không
/// làm app hỏng, chỉ làm hai bên ra hai con số khác nhau cho cùng một tháng.
///
/// Chọn nhân 100 cho **mọi loại tiền**, không tra bảng số chữ số thập phân theo ISO:
/// server đang lưu `decimal(18,2)` nên nhân 100 là khớp tuyệt đối với mọi giá trị nó
/// gửi xuống. VND không có phần lẻ thì giá trị chỉ luôn tận cùng bằng hai số 0 —
/// đổi lại, không cần bảng tra và không có loại tiền nào rơi ra ngoài quy tắc.
///
/// int64 chứa được tới hơn 92 triệu tỷ đơn vị nên không có nguy cơ tràn với VND.
class Money {
  const Money._();

  /// Số chữ số thập phân mà server dùng — `decimal(18,2)`.
  static const int _scale = 100;

  /// Từ số tiền hiển thị sang dạng lưu trữ.
  ///
  /// Làm tròn thay vì cắt đuôi: `double` không biểu diễn chính xác được 0.07, nên
  /// `40.07 * 100` ra 4006.9999... và cắt đuôi sẽ mất một xu.
  static int toStorage(double amount) => (amount * _scale).round();

  /// Từ dạng lưu trữ về số tiền hiển thị.
  static double fromStorage(int stored) => stored / _scale;
}
