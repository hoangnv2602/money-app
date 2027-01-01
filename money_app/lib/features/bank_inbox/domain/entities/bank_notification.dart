/// Thông báo thô của app ngân hàng, do phần Android giữ lại trên máy.
class BankNotification {
  final String id;
  final String packageName;
  final String title;
  final String text;
  final DateTime postedAt;

  const BankNotification({
    required this.id,
    required this.packageName,
    required this.title,
    required this.text,
    required this.postedAt,
  });
}
