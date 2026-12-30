import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_period.dart';

void main() {
  // Chủ Nhật 16/8/2026, 14:23. Chọn Chủ Nhật có chủ đích: đây là ngày mà cách tính
  // "tuần bắt đầu từ Chủ Nhật" của Material cho ra kết quả khác hẳn cách của ta.
  final now = DateTime(2026, 8, 16, 14, 23, 45);

  ({DateTime? start, DateTime? end}) range(PeriodMode mode, int index,
          {DateTimeRange? custom}) =>
      TransactionPeriod.range(mode, index, now: now, custom: custom);

  String label(PeriodMode mode, int index, {DateTimeRange? custom}) =>
      TransactionPeriod.label(mode, index, now: now, custom: custom);

  group('kỳ tương lai', () {
    /// Bắt đầu từ **ngày mai**, không phải từ phút sau.
    ///
    /// Mốc theo phút trôi liên tục nên khoá cache của kỳ đang xem đổi mỗi phút, và
    /// khoản vừa ghi rơi ra ngoài kỳ ngay sau khi lưu. Theo ngày thì mốc đứng yên, và
    /// "lát nữa hôm nay" cũng không phải tương lai theo cách người dùng hiểu.
    test('bắt đầu từ đầu ngày mai và không có mốc kết thúc', () {
      for (final mode in [
        PeriodMode.day,
        PeriodMode.week,
        PeriodMode.month,
        PeriodMode.quarter,
        PeriodMode.year,
      ]) {
        final r = range(mode, TransactionPeriod.future);

        expect(r.start, DateTime(2026, 8, 17), reason: '$mode');
        expect(r.end, isNull, reason: '$mode');
      }
    });
  });

  group('theo tuần', () {
    test('tuần này bắt đầu từ Thứ 2 chứ không phải Chủ Nhật', () {
      final r = range(PeriodMode.week, TransactionPeriod.current);

      // 16/8/2026 là Chủ Nhật; Thứ 2 của tuần đó là 10/8.
      expect(r.start, DateTime(2026, 8, 10));
      expect(r.end, DateTime(2026, 8, 16, 23, 59, 59));
    });

    test('tuần trước là trọn bảy ngày', () {
      final r = range(PeriodMode.week, 2);

      expect(r.start, DateTime(2026, 8, 3));
      expect(r.end, DateTime(2026, 8, 9, 23, 59, 59));
    });

    /// Lùi qua mốc đầu tháng: cộng trừ ngày phải tự mượn tháng, không được kẹp lại.
    test('lùi nhiều tuần thì vượt được sang tháng trước', () {
      final r = range(PeriodMode.week, 4);

      expect(r.start, DateTime(2026, 7, 20));
      expect(r.end, DateTime(2026, 7, 26, 23, 59, 59));
    });

    test('nhãn: hai tuần gần nhất gọi tên, xa hơn ghi rõ ngày', () {
      expect(label(PeriodMode.week, 1), 'Tuần này');
      expect(label(PeriodMode.week, 2), 'Tuần trước');
      expect(label(PeriodMode.week, 4), '20/07 - 26/07');
    });
  });

  group('theo tháng', () {
    test('tháng này dừng ở hết hôm nay, không lấn sang phần còn lại của tháng', () {
      final r = range(PeriodMode.month, TransactionPeriod.current);

      expect(r.start, DateTime(2026, 8, 1));
      expect(r.end, DateTime(2026, 8, 16, 23, 59, 59));
    });

    test('tháng cũ là trọn tháng', () {
      final r = range(PeriodMode.month, 2);

      expect(r.start, DateTime(2026, 7, 1));
      expect(r.end, DateTime(2026, 7, 31, 23, 59, 59));
    });

    test('lùi quá đầu năm thì sang năm trước', () {
      final r = range(PeriodMode.month, 9);

      expect(r.start, DateTime(2025, 12, 1));
      expect(r.end, DateTime(2025, 12, 31, 23, 59, 59));
    });

    test('nhãn', () {
      expect(label(PeriodMode.month, 1), 'Tháng này');
      expect(label(PeriodMode.month, 2), 'Tháng trước');
      expect(label(PeriodMode.month, 4), '05/2026');
    });
  });

  group('theo quý', () {
    test('quý này bắt đầu ở tháng đầu quý', () {
      final r = range(PeriodMode.quarter, TransactionPeriod.current);

      // Tháng 8 thuộc quý 3, bắt đầu từ 1/7.
      expect(r.start, DateTime(2026, 7, 1));
      expect(r.end, DateTime(2026, 8, 16, 23, 59, 59));
    });

    test('quý trước là trọn ba tháng', () {
      final r = range(PeriodMode.quarter, 2);

      expect(r.start, DateTime(2026, 4, 1));
      expect(r.end, DateTime(2026, 6, 30, 23, 59, 59));
    });

    test('lùi quá đầu năm thì sang quý của năm trước', () {
      final r = range(PeriodMode.quarter, 4);

      expect(r.start, DateTime(2025, 10, 1));
      expect(r.end, DateTime(2025, 12, 31, 23, 59, 59));
    });

    test('nhãn', () {
      expect(label(PeriodMode.quarter, 1), 'Quý này');
      expect(label(PeriodMode.quarter, 2), 'Quý trước');
      expect(label(PeriodMode.quarter, 4), 'Q4/2025');
    });
  });

  group('theo ngày', () {
    test('hôm nay dừng ở hết hôm nay', () {
      final r = range(PeriodMode.day, TransactionPeriod.current);

      expect(r.start, DateTime(2026, 8, 16));
      expect(r.end, DateTime(2026, 8, 16, 23, 59, 59));
    });

    test('hôm qua là trọn một ngày', () {
      final r = range(PeriodMode.day, 2);

      expect(r.start, DateTime(2026, 8, 15));
      expect(r.end, DateTime(2026, 8, 15, 23, 59, 59));
    });

    test('nhãn', () {
      expect(label(PeriodMode.day, 1), 'Hôm nay');
      expect(label(PeriodMode.day, 2), 'Hôm qua');
      expect(label(PeriodMode.day, 4), '13/08');
    });
  });

  group('theo năm', () {
    test('năm nay bắt đầu từ 1/1', () {
      final r = range(PeriodMode.year, TransactionPeriod.current);

      expect(r.start, DateTime(2026, 1, 1));
      expect(r.end, DateTime(2026, 8, 16, 23, 59, 59));
    });

    test('năm trước là trọn 12 tháng', () {
      final r = range(PeriodMode.year, 2);

      expect(r.start, DateTime(2025, 1, 1));
      expect(r.end, DateTime(2025, 12, 31, 23, 59, 59));
    });

    test('nhãn', () {
      expect(label(PeriodMode.year, 1), 'Năm nay');
      expect(label(PeriodMode.year, 2), 'Năm trước');
      expect(label(PeriodMode.year, 4), '2023');
    });
  });

  group('tất cả', () {
    test('không có mốc đầu, mốc cuối dừng ở hết hôm nay', () {
      final r = range(PeriodMode.all, 0);

      expect(r.start, isNull);
      expect(r.end, DateTime(2026, 8, 16, 23, 59, 59));
    });

    test('chỉ có đúng một kỳ', () {
      expect(TransactionPeriod.count(PeriodMode.all, DateTime(2020, 1, 1), now: now), 1);
    });

    test('nhãn luôn là "Tất cả"', () {
      expect(label(PeriodMode.all, 0), 'Tất cả');
    });
  });

  group('khoảng tuỳ chọn', () {
    final custom = DateTimeRange(
      start: DateTime(2026, 3, 5),
      end: DateTime(2026, 4, 20),
    );

    /// Mốc cuối phải là hết ngày: cắt ở 00:00 thì mất sạch giao dịch của chính ngày đó.
    test('lấy trọn từ đầu ngày đầu tới hết ngày cuối', () {
      final r = range(PeriodMode.custom, 0, custom: custom);

      expect(r.start, DateTime(2026, 3, 5));
      expect(r.end, DateTime(2026, 4, 20, 23, 59, 59));
    });

    test('chỉ có đúng một kỳ, không có kỳ tương lai để vuốt sang', () {
      expect(TransactionPeriod.count(PeriodMode.custom, DateTime(2020, 1, 1), now: now), 1);
    });

    test('nhãn là chính khoảng đã chọn', () {
      expect(label(PeriodMode.custom, 0, custom: custom), '05/03/2026 - 20/04/2026');
    });
  });

  group('số kỳ vuốt được', () {
    test('chưa có giao dịch nào thì vẫn đủ ba ô', () {
      for (final mode in PeriodMode.values) {
        if (mode == PeriodMode.custom || mode == PeriodMode.all) continue;
        expect(TransactionPeriod.count(mode, null, now: now), 3, reason: '$mode');
      }
    });

    /// Đây là lý do tồn tại của hàm này: chỉ mở đúng số kỳ có dữ liệu, không dựng sẵn
    /// ba chục tab trống.
    test('đếm tới đúng kỳ của giao dịch cũ nhất', () {
      // Tháng 4 -> tháng 8 là lùi 4 tháng, +2 cho tương lai và tháng này.
      expect(
        TransactionPeriod.count(PeriodMode.month, DateTime(2026, 4, 3), now: now),
        6,
      );

      // Quý 2 -> quý 3 là lùi 1 quý.
      expect(
        TransactionPeriod.count(PeriodMode.quarter, DateTime(2026, 4, 3), now: now),
        3,
      );

      // 3/4 (tuần bắt đầu 30/3) -> tuần bắt đầu 10/8 là 19 tuần.
      expect(
        TransactionPeriod.count(PeriodMode.week, DateTime(2026, 4, 3), now: now),
        21,
      );
    });

    test('không vượt trần dù dữ liệu cũ tới mức vô lý', () {
      expect(
        TransactionPeriod.count(PeriodMode.week, DateTime(1900, 1, 1), now: now),
        1200,
      );
    });
  });

  /// Hai kỳ liền nhau không được hở và không được chồng: hở thì giao dịch biến mất khỏi
  /// mọi tab, chồng thì bị đếm hai lần vào hai kỳ.
  test('các kỳ khớp mép nhau, không hở không chồng', () {
    for (final mode in [
      PeriodMode.day,
      PeriodMode.week,
      PeriodMode.month,
      PeriodMode.quarter,
      PeriodMode.year,
    ]) {
      for (var index = 1; index < 8; index++) {
        final older = range(mode, index + 1);
        final newer = range(mode, index);

        expect(
          older.end!.add(const Duration(seconds: 1)),
          newer.start,
          reason: '$mode, kỳ $index',
        );
      }

      // Kỳ đang diễn ra nối thẳng vào kỳ tương lai.
      expect(
        range(mode, TransactionPeriod.current).end!.add(const Duration(seconds: 1)),
        range(mode, TransactionPeriod.future).start,
        reason: '$mode, giáp ranh tương lai',
      );
    }
  });
}
