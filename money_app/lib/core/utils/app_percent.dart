/// Phần trăm tiến độ (mục tiêu, ngân sách) để hiển thị.
///
/// Bỏ phần lẻ chứ không làm tròn: 99,6% mà ghi "100%" thì người dùng tưởng đã đạt mục
/// tiêu trong khi vẫn còn thiếu tiền.
String progressPercentText(double percent) {
  // Bù sai số nhị phân: 0.29 * 100 ra 28.999999999999996.
  return '${(percent + 1e-9).floor()}%';
}
