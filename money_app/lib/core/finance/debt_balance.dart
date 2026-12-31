/// Còn nợ nhau bao nhiêu với một người, trong một loại tiền.
class DebtBalance {
  final String name;
  final String currency;

  /// Số nguyên phần trăm đơn vị. Dương = họ nợ mình, âm = mình nợ họ, 0 = đã xong.
  final int net;

  /// Hạn gần nhất trong những khoản còn chưa trả hết.
  final DateTime? dueDate;

  /// Ví của giao dịch gần nhất, để điền sẵn khi ghi khoản trả: cùng loại tiền với khoản nợ.
  final String walletId;

  const DebtBalance({
    required this.name,
    required this.currency,
    required this.net,
    required this.walletId,
    this.dueDate,
  });

  /// "Lan", "lan " và "LAN" là một người.
  static String keyOf(String name) =>
      name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
