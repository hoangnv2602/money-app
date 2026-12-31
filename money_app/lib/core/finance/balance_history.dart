/// Số dư cuối mỗi ngày của một phạm vi ví, tính sẵn một lần để cả danh sách dùng chung.
class BalanceHistory {
  final int _initial;

  /// Những ngày có phát sinh, tăng dần, kèm số dư cuối ngày đó.
  final List<(DateTime day, int balance)> _days;

  const BalanceHistory._(this._initial, this._days);

  factory BalanceHistory.of(int initial, Map<DateTime, int> netByDay) {
    var balance = initial;
    final days = netByDay.keys.toList()..sort();
    return BalanceHistory._(initial, [for (final day in days) (day, balance += netByDay[day]!)]);
  }

  int endOf(DateTime day) {
    var low = 0;
    var high = _days.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (_days[middle].$1.isAfter(day)) {
        high = middle;
      } else {
        low = middle + 1;
      }
    }
    return low == 0 ? _initial : _days[low - 1].$2;
  }
}
