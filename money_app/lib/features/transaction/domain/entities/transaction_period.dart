/// Cách chia kỳ của sổ giao dịch.
///
/// Tách hẳn khỏi màn hình vì đây là phần dễ sai nhất: mốc đầu/cuối lệch một giây là
/// giao dịch rơi sang kỳ bên cạnh, mà nhìn giao diện thì không thấy được. Ở đây toàn
/// hàm thuần, không phụ thuộc widget, nên kiểm bằng test rẻ và chắc.
library;

import 'package:flutter/material.dart' show DateTimeRange;

import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/locale/app_text.dart';
import '../../../../core/utils/app_date_format.dart';

enum PeriodMode { day, week, month, quarter, year, custom, all }

/// Chỉ số kỳ đếm lùi về quá khứ:
///   0 = Tương lai (mọi giao dịch sau thời điểm hiện tại)
///   1 = kỳ đang diễn ra (đầu kỳ -> bây giờ)
///   2 = kỳ liền trước, trọn kỳ
///   3+ = xa hơn nữa
///
/// Riêng [PeriodMode.custom] và [PeriodMode.all] chỉ có đúng một kỳ (chỉ số 0):
/// khoảng tự đặt thì không có "kỳ liền trước" nào để mà vuốt sang, còn "Tất cả" đã là
/// trọn lịch sử nên không chia nhỏ ra được nữa.
class TransactionPeriod {
  const TransactionPeriod._();

  static const int future = 0;
  static const int current = 1;

  /// Tối thiểu ba kỳ để thanh kỳ luôn đủ ba ô, kể cả khi chưa có giao dịch nào.
  static const int minCount = 3;

  /// Khoảng thời gian của một kỳ.
  ///
  /// [firstWeekday] chỉ có ý nghĩa với [PeriodMode.week] — giá trị `DateTime.weekday`
  /// (1=Thứ 2...7=CN) của ngày được coi là đầu tuần. Mặc định Thứ 2, đúng hành vi app đã
  /// có từ trước; đổi được qua cài đặt "Chọn ngày đầu tuần".
  static ({DateTime? start, DateTime? end}) range(
    PeriodMode mode,
    int index, {
    required DateTime now,
    DateTimeRange? custom,
    int firstWeekday = DateTime.monday,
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

    // "Tất cả": trọn lịch sử tính đến hết hôm nay. start = null cho FinanceService hiểu
    // là không có gì trước đó (xem periodBalance); end vẫn chặn ở hết hôm nay như kỳ
    // đang diễn ra của mọi mode khác — giao dịch ghi cho tương lai vẫn không được tính,
    // đúng quy tắc "giao dịch tương lai không tính vào đã chi".
    if (mode == PeriodMode.all) {
      return (start: null, end: boundary.subtract(const Duration(seconds: 1)));
    }

    if (index == future) return (start: boundary, end: null);

    final back = index - current;
    final start = _shift(mode, _startOfUnit(mode, today, firstWeekday: firstWeekday), -back);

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
    int firstWeekday = DateTime.monday,
  }) {
    if (mode == PeriodMode.custom) {
      if (custom == null) return appText.exportCustomRange;
      return '${_shortDate(custom.start)} - ${_shortDate(custom.end)}';
    }

    if (mode == PeriodMode.all) return appText.periodAll;

    if (index == future) return appText.periodFuture;

    final back = index - current;

    // Hai kỳ gần nhất gọi tên theo lối nói thường; xa hơn thì phải ghi rõ là kỳ nào,
    // "ba tuần trước" đếm ngược trong đầu còn mệt hơn đọc ngày.
    return switch ((mode, back)) {
      (PeriodMode.day, 0) => appText.todayShort,
      (PeriodMode.day, 1) => appText.yesterdayShort,
      (PeriodMode.week, 0) => appText.thisWeekLabel,
      (PeriodMode.week, 1) => appText.lastWeekLabel,
      (PeriodMode.month, 0) => appText.thisMonthLabel,
      (PeriodMode.month, 1) => appText.exportLastMonth,
      (PeriodMode.quarter, 0) => appText.periodThisQuarter,
      (PeriodMode.quarter, 1) => appText.periodLastQuarter,
      (PeriodMode.year, 0) => appText.exportThisYear,
      (PeriodMode.year, 1) => appText.periodLastYear,
      (PeriodMode.day, _) =>
        _dayMonth(_shift(mode, _startOfUnit(mode, now), -back)),
      (PeriodMode.week, _) =>
        _weekLabel(_shift(mode, _startOfUnit(mode, now, firstWeekday: firstWeekday), -back)),
      (PeriodMode.month, _) => _monthLabel(_shift(mode, _startOfUnit(mode, now), -back)),
      (PeriodMode.quarter, _) =>
        _quarterLabel(_shift(mode, _startOfUnit(mode, now), -back)),
      (PeriodMode.year, _) =>
        '${_shift(mode, _startOfUnit(mode, now), -back).year}',
      _ => '',
    };
  }

  /// Số kỳ vuốt được: tương lai + kỳ này + các kỳ đã qua **có phát sinh**.
  ///
  /// Không dựng sẵn ba năm nữa: người dùng mới dùng app một tháng mà vuốt qua ba chục
  /// tab trống thì chẳng khác gì màn hình hỏng.
  static int count(
    PeriodMode mode,
    DateTime? earliest, {
    required DateTime now,
    int firstWeekday = DateTime.monday,
  }) {
    if (mode == PeriodMode.custom) return 1;
    if (mode == PeriodMode.all) return 1;
    if (earliest == null) return minCount;

    final back = _unitsBetween(
      mode,
      _startOfUnit(mode, earliest, firstWeekday: firstWeekday),
      _startOfUnit(mode, now, firstWeekday: firstWeekday),
    );

    // +2 cho kỳ "Tương lai" và kỳ đang diễn ra.
    return (back + 2).clamp(minCount, 1200);
  }

  static String modeLabel(PeriodMode mode) => switch (mode) {
        PeriodMode.day => appText.modeDay,
        PeriodMode.week => appText.modeWeek,
        PeriodMode.month => appText.modeMonth,
        PeriodMode.quarter => appText.modeQuarter,
        PeriodMode.year => appText.modeYear,
        PeriodMode.custom => appText.modeCustom,
        PeriodMode.all => appText.periodAll,
      };

  // --- mốc đầu đơn vị ---

  static DateTime _startOfUnit(
    PeriodMode mode,
    DateTime value, {
    int firstWeekday = DateTime.monday,
  }) =>
      switch (mode) {
        PeriodMode.day => _dateOnly(value),
        // Mặc định Thứ 2, đúng cách người Việt đọc lịch — đổi được qua cài đặt.
        PeriodMode.week => DateTime(
            value.year,
            value.month,
            value.day - ((value.weekday - firstWeekday + 7) % 7),
          ),
        PeriodMode.month => MonthStart.of(value),
        PeriodMode.quarter => DateTime(value.year, ((value.month - 1) ~/ 3) * 3 + 1),
        PeriodMode.year => DateTime(value.year),
        // Không bao giờ thật sự tới đây (range()/count() chặn từ trước), chỉ để switch
        // đủ nhánh cho enum.
        PeriodMode.custom || PeriodMode.all => _dateOnly(value),
      };

  /// Dịch [start] đi [units] đơn vị. Dùng số học trên trường của DateTime chứ không
  /// cộng Duration: cộng 30 ngày không ra tháng sau, và cộng giờ thì lệch khi đổi múi.
  static DateTime _shift(PeriodMode mode, DateTime start, int units) => switch (mode) {
        PeriodMode.day => DateTime(start.year, start.month, start.day + units),
        PeriodMode.week => DateTime(start.year, start.month, start.day + units * 7),
        PeriodMode.month => DateTime(start.year, start.month + units, start.day),
        PeriodMode.quarter => DateTime(start.year, start.month + units * 3),
        PeriodMode.year => DateTime(start.year + units),
        PeriodMode.custom || PeriodMode.all => start,
      };

  static int _unitsBetween(PeriodMode mode, DateTime from, DateTime to) => switch (mode) {
        PeriodMode.day => to.difference(from).inDays,
        // Cả hai đều là đầu tuần lúc 00:00 (cùng một ngày trong tuần, do cùng gọi
        // _startOfUnit với cùng firstWeekday) nên chia cho 7 là đủ; không có DST ở VN,
        // mà kể cả lệch một giờ thì phép chia nguyên vẫn ra đúng số tuần.
        PeriodMode.week => to.difference(from).inDays ~/ 7,
        PeriodMode.month => (to.year - from.year) * 12 + (to.month - from.month),
        PeriodMode.quarter => ((to.year - from.year) * 12 + (to.month - from.month)) ~/ 3,
        PeriodMode.year => to.year - from.year,
        PeriodMode.custom || PeriodMode.all => 0,
      };

  // --- nhãn ---

  static String _weekLabel(DateTime start) {
    final end = start.add(const Duration(days: 6));
    return '${_dayMonth(start)} - ${_dayMonth(end)}';
  }

  static String _monthLabel(DateTime start) {
    if (start.day == 1) return '${_two(start.month)}/${start.year}';
    // "11/2026" mà gồm cả nửa đầu tháng 12 thì phải nói rõ từ ngày nào tới ngày nào.
    return '${_dayMonth(start)} - ${_dayMonth(DateTime(start.year, start.month + 1, start.day - 1))}';
  }

  static String _quarterLabel(DateTime start) =>
      'Q${(start.month - 1) ~/ 3 + 1}/${start.year}';

  static String _dayMonth(DateTime value) => AppDateFormat.dayMonth(value);

  static String _shortDate(DateTime value) => AppDateFormat.date(value);

  static String _two(int value) => value.toString().padLeft(2, '0');

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime _endOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day, 23, 59, 59);
}
