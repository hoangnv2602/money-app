/// Cách chia kỳ của sổ giao dịch.
///
/// Tách hẳn khỏi màn hình vì đây là phần dễ sai nhất: mốc đầu/cuối lệch một giây là
/// giao dịch rơi sang kỳ bên cạnh, mà nhìn giao diện thì không thấy được. Ở đây toàn
/// hàm thuần, không phụ thuộc widget, nên kiểm bằng test rẻ và chắc.
library;

import 'package:flutter/material.dart' show DateTimeRange;

enum PeriodMode { week, month, quarter, custom }

/// Chỉ số kỳ đếm lùi về quá khứ:
///   0 = Tương lai (mọi giao dịch sau thời điểm hiện tại)
///   1 = kỳ đang diễn ra (đầu kỳ -> bây giờ)
///   2 = kỳ liền trước, trọn kỳ
///   3+ = xa hơn nữa
///
/// Riêng [PeriodMode.custom] chỉ có đúng một kỳ (chỉ số 0) là khoảng người dùng chọn:
/// một khoảng tự đặt thì không có "kỳ liền trước" nào để mà vuốt sang.
class TransactionPeriod {
  const TransactionPeriod._();

  static const int future = 0;
  static const int current = 1;

  /// Tối thiểu ba kỳ để thanh kỳ luôn đủ ba ô, kể cả khi chưa có giao dịch nào.
  static const int minCount = 3;

  /// Khoảng thời gian của một kỳ.
  static ({DateTime? start, DateTime? end}) range(
    PeriodMode mode,
    int index, {
    required DateTime now,
    DateTimeRange? custom,
  }) {
    if (mode == PeriodMode.custom) {
      if (custom == null) return (start: null, end: null);

      return (
        start: _dateOnly(custom.start),
        // Hết ngày cuối, không phải 00:00 của nó — chọn "tới 20/8" mà cắt ở đầu ngày
        // thì mất sạch giao dịch của chính ngày 20.
        end: _endOfDay(custom.end),
      );
    }

    final today = _dateOnly(now);

    // Ranh giới giữa "đã qua" và "tương lai" đặt ở **hết ngày hôm nay**, không phải ở
    // thời điểm hiện tại.
    //
    // Cắt theo phút thì mốc trôi liên tục, và cả hai hệ quả đều đã xảy ra thật:
    // - khoá cache của kỳ đang xem đổi mỗi phút, nên dữ liệu vừa tải xong đã lạc khoá;
    // - khoản ghi lúc 15:07 nằm sau mốc tính lúc 15:05, rơi khỏi kỳ đang xem và chỉ
    //   hiện lại sau khi mở lại app — chuyển tiền xong không thấy tiền đâu.
    //
    // Theo ngày thì mốc đứng yên suốt cả ngày, và "lát nữa hôm nay" vốn cũng không phải
    // là tương lai theo cách người dùng hiểu.
    final boundary = today.add(const Duration(days: 1));

    if (index == future) return (start: boundary, end: null);

    final back = index - current;
    final start = _shift(mode, _startOfUnit(mode, today), -back);

    if (back == 0) {
      // Kỳ đang diễn ra dừng ở hết hôm nay, không lấn sang phần còn lại của kỳ.
      // Trừ một giây để không chồng lấn với kỳ Tương lai; Drift lưu DateTime ở độ phân
      // giải giây nên đây là bước nhỏ nhất có ý nghĩa.
      return (start: start, end: boundary.subtract(const Duration(seconds: 1)));
    }

    return (
      start: start,
      end: _shift(mode, start, 1).subtract(const Duration(seconds: 1)),
    );
  }

  /// Nhãn hiện trên thanh kỳ.
  static String label(
    PeriodMode mode,
    int index, {
    required DateTime now,
    DateTimeRange? custom,
  }) {
    if (mode == PeriodMode.custom) {
      if (custom == null) return 'Tuỳ chọn';
      return '${_shortDate(custom.start)} - ${_shortDate(custom.end)}';
    }

    if (index == future) return 'Tương lai';

    final back = index - current;

    // Hai kỳ gần nhất gọi tên theo lối nói thường; xa hơn thì phải ghi rõ là kỳ nào,
    // "ba tuần trước" đếm ngược trong đầu còn mệt hơn đọc ngày.
    return switch ((mode, back)) {
      (PeriodMode.week, 0) => 'Tuần này',
      (PeriodMode.week, 1) => 'Tuần trước',
      (PeriodMode.month, 0) => 'Tháng này',
      (PeriodMode.month, 1) => 'Tháng trước',
      (PeriodMode.quarter, 0) => 'Quý này',
      (PeriodMode.quarter, 1) => 'Quý trước',
      (PeriodMode.week, _) => _weekLabel(_shift(mode, _startOfUnit(mode, now), -back)),
      (PeriodMode.month, _) => _monthLabel(_shift(mode, _startOfUnit(mode, now), -back)),
      (PeriodMode.quarter, _) =>
        _quarterLabel(_shift(mode, _startOfUnit(mode, now), -back)),
      _ => '',
    };
  }

  /// Số kỳ vuốt được: tương lai + kỳ này + các kỳ đã qua **có phát sinh**.
  ///
  /// Không dựng sẵn ba năm nữa: người dùng mới dùng app một tháng mà vuốt qua ba chục
  /// tab trống thì chẳng khác gì màn hình hỏng.
  static int count(PeriodMode mode, DateTime? earliest, {required DateTime now}) {
    if (mode == PeriodMode.custom) return 1;
    if (earliest == null) return minCount;

    final back = _unitsBetween(mode, _startOfUnit(mode, earliest), _startOfUnit(mode, now));

    // +2 cho kỳ "Tương lai" và kỳ đang diễn ra.
    return (back + 2).clamp(minCount, 1200);
  }

  static String modeLabel(PeriodMode mode) => switch (mode) {
        PeriodMode.week => 'Theo tuần',
        PeriodMode.month => 'Theo tháng',
        PeriodMode.quarter => 'Theo quý',
        PeriodMode.custom => 'Khoảng thời gian tuỳ chọn',
      };

  // --- mốc đầu đơn vị ---

  static DateTime _startOfUnit(PeriodMode mode, DateTime value) => switch (mode) {
        // Tuần bắt đầu từ Thứ 2, đúng cách người Việt đọc lịch.
        PeriodMode.week =>
          DateTime(value.year, value.month, value.day - (value.weekday - DateTime.monday)),
        PeriodMode.month => DateTime(value.year, value.month),
        PeriodMode.quarter => DateTime(value.year, ((value.month - 1) ~/ 3) * 3 + 1),
        PeriodMode.custom => _dateOnly(value),
      };

  /// Dịch [start] đi [units] đơn vị. Dùng số học trên trường của DateTime chứ không
  /// cộng Duration: cộng 30 ngày không ra tháng sau, và cộng giờ thì lệch khi đổi múi.
  static DateTime _shift(PeriodMode mode, DateTime start, int units) => switch (mode) {
        PeriodMode.week => DateTime(start.year, start.month, start.day + units * 7),
        PeriodMode.month => DateTime(start.year, start.month + units),
        PeriodMode.quarter => DateTime(start.year, start.month + units * 3),
        PeriodMode.custom => start,
      };

  static int _unitsBetween(PeriodMode mode, DateTime from, DateTime to) => switch (mode) {
        // Cả hai đều là Thứ 2 lúc 00:00 nên chia cho 7 là đủ; không có DST ở VN, mà kể
        // cả lệch một giờ thì phép chia nguyên vẫn ra đúng số tuần.
        PeriodMode.week => to.difference(from).inDays ~/ 7,
        PeriodMode.month => (to.year - from.year) * 12 + (to.month - from.month),
        PeriodMode.quarter => ((to.year - from.year) * 12 + (to.month - from.month)) ~/ 3,
        PeriodMode.custom => 0,
      };

  // --- nhãn ---

  static String _weekLabel(DateTime start) {
    final end = start.add(const Duration(days: 6));
    return '${_dayMonth(start)} - ${_dayMonth(end)}';
  }

  static String _monthLabel(DateTime start) =>
      '${_two(start.month)}/${start.year}';

  static String _quarterLabel(DateTime start) =>
      'Q${(start.month - 1) ~/ 3 + 1}/${start.year}';

  static String _dayMonth(DateTime value) => '${_two(value.day)}/${_two(value.month)}';

  static String _shortDate(DateTime value) => '${_dayMonth(value)}/${value.year}';

  static String _two(int value) => value.toString().padLeft(2, '0');

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime _endOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day, 23, 59, 59);
}
