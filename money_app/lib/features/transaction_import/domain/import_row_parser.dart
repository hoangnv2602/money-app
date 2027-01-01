import 'import_field.dart';
import 'import_issue.dart';
import 'import_row.dart';
import 'import_table.dart';
import 'table_reader.dart';
import 'xlsx_reader.dart';
import '../../../core/locale/app_text.dart';
import '../../transaction/domain/entities/transaction.dart';

/// Đọc từng dòng của bảng. Dòng hỏng thì báo lại chứ không bỏ qua im lặng.
class ImportRowParser {
  const ImportRowParser._();

  static const _maxAmount = 1e13;

  static (List<ImportRow>, List<ImportIssue>) parse(ImportTable table, {required DateTime now}) {
    final rows = <ImportRow>[];
    final issues = <ImportIssue>[];

    Object? cell(List<Object?> row, ImportField field) {
      final index = table.columns[field];
      return index == null || index >= row.length ? null : row[index];
    }

    String text(List<Object?> row, ImportField field) => switch (cell(row, field)) {
          null => '',
          final num n when n == n.roundToDouble() => n.toStringAsFixed(0),
          final value => '$value'.trim(),
        };

    final monthFirst = _isMonthFirst([for (final r in table.rows) cell(r, ImportField.date)]);
    // Chỉ khi file có số âm thì số dương mới có nghĩa là tiền vào.
    final hasSigns = table.rows.any((r) => (parseAmount(cell(r, ImportField.amount)) ?? 0) < 0);

    for (final (index, row) in table.rows.indexed) {
      if (TableReader.isBlank(row)) continue;
      final line = table.firstLine + index;
      final date = parseDate(cell(row, ImportField.date), monthFirst: monthFirst, now: now);
      final (signed, columnSaysOutgoing) = _amountOf(
        cell(row, ImportField.amount),
        cell(row, ImportField.moneyIn),
        cell(row, ImportField.moneyOut),
      );

      // Dòng tổng cộng ở cuối file: không ngày, không báo lỗi làm người dùng hoang mang.
      if (date == null && _isSummary(row)) continue;
      if (date == null) {
        issues.add(ImportIssue(line, appText.importBadDate));
        continue;
      }
      if (signed == null) {
        issues.add(ImportIssue(line, appText.importBadAmount));
        continue;
      }
      if (signed == 0) {
        issues.add(ImportIssue(line, appText.importZeroAmount));
        continue;
      }
      if (signed.abs() > _maxAmount) {
        issues.add(ImportIssue(line, appText.importAmountTooLarge));
        continue;
      }

      final category = text(row, ImportField.category);
      final (kind, labelSaysOutgoing) = switch (_typeOf(text(row, ImportField.type))) {
        (ImportKind.normal, null) => _transferCategories[ImportTable.normalize(category)] ?? (ImportKind.normal, null),
        final found => found,
      };
      rows.add(ImportRow(
        line: line,
        date: date,
        amount: signed.abs(),
        isOutgoing: labelSaysOutgoing ??
            columnSaysOutgoing ??
            (hasSigns || kind != ImportKind.normal ? signed < 0 : null),
        kind: kind,
        category: category,
        wallet: text(row, ImportField.wallet),
        currency: _currencyOf(text(row, ImportField.currency)),
        note: text(row, ImportField.note),
        person: text(row, ImportField.person),
        dueDate: parseDate(cell(row, ImportField.dueDate), monthFirst: monthFirst, now: now),
      ));
    }
    return (rows, issues);
  }

  static bool _isSummary(List<Object?> row) => row.whereType<String>().any((c) =>
      RegExp(r'^(tong|tong cong|total|so du|cong)\b').hasMatch(ImportTable.normalize(c)));

  static (double?, bool?) _amountOf(Object? amount, Object? moneyIn, Object? moneyOut) {
    if (parseAmount(amount) case final value?) return (value, null);
    final income = parseAmount(moneyIn)?.abs() ?? 0;
    final expense = parseAmount(moneyOut)?.abs() ?? 0;
    // Có cả hai thì không biết dòng này là gì, thà báo còn hơn trừ cho nhau.
    if (income > 0 && expense > 0) return (null, null);
    if (income > 0) return (income, false);
    if (expense > 0) return (expense, true);
    return (parseAmount(moneyIn) ?? parseAmount(moneyOut), null);
  }

  static (ImportKind, bool?) _kindOf(TransactionType type) => switch (type) {
        TransactionType.income || TransactionType.expense => (ImportKind.normal, type.isOutgoing),
        _ when type.isTransfer => (ImportKind.transfer, type.isOutgoing),
        // Nhãn không cho biết chiều tiền, dấu của số tiền mới cho biết.
        _ => (type.isDebt ? ImportKind.debt : ImportKind.adjustment, null),
      };

  /// Money Lover không có cột loại giao dịch, chuyển tiền giữa hai ví chỉ nhận ra được bằng tên danh mục.
  static const _transferCategories = <String, (ImportKind, bool?)>{
    'chi sang so': (ImportKind.transfer, true),
    'thu tu so': (ImportKind.transfer, false),
    'outgoing transfer': (ImportKind.transfer, true),
    'incoming transfer': (ImportKind.transfer, false),
  };

  static (ImportKind, bool?) _typeOf(String label) {
    final name = ImportTable.normalize(label);
    bool has(String pattern) => RegExp('\\b($pattern)\\b').hasMatch(name);

    if (name.isEmpty) return (ImportKind.normal, null);
    if (!const {'vi', 'en'}.contains(appText.localeName)) {
      for (final type in TransactionType.values) {
        if (ImportTable.normalize(type.displayName) == name) return _kindOf(type);
      }
    }
    if (has('dieu chinh|adjustment')) return (ImportKind.adjustment, null);
    if (has('chuyen di|transfer out')) return (ImportKind.transfer, true);
    if (has('nhan ve|transfer in')) return (ImportKind.transfer, false);
    if (has('chuyen tien|chuyen vi|transfer')) return (ImportKind.transfer, null);
    if (has('cho vay|tra no')) return (ImportKind.debt, true);
    if (has('di vay|thu no')) return (ImportKind.debt, false);
    if (has('vay no|vay muon|debt|loan')) return (ImportKind.debt, null);
    if (has('thu|thu nhap|tien vao|income|credit')) return (ImportKind.normal, false);
    if (has('chi|chi tieu|tien ra|expense|debit')) return (ImportKind.normal, true);
    return (ImportKind.normal, null);
  }

  static String _currencyOf(String text) => switch (text.toUpperCase()) {
        'Đ' || '₫' || 'VNĐ' || 'ĐỒNG' => 'VND',
        r'$' => 'USD',
        '€' => 'EUR',
        final code => code,
      };

  /// "35.000" và "1,250,000" là phân cách nghìn; "12,5" và "1.234,56" có số lẻ.
  static double? parseAmount(Object? cell) {
    if (cell is num) return cell.toDouble();
    if (cell is! String) return null;

    var text = cell
        .toLowerCase()
        .replaceAll(RegExp(r'vnđ|vnd|usd|eur|đồng|[đ₫$€\s\u00A0\u202F]'), '')
        .replaceAll('−', '-');
    final isNegative = text.startsWith('-') || text.endsWith('-') || text.startsWith('(');
    text = text.replaceAll(RegExp(r'^[-+(]+|[-)]+$'), '');
    if (!RegExp(r'^\d[\d.,]*$').hasMatch(text)) return null;

    final dot = text.lastIndexOf('.');
    final comma = text.lastIndexOf(',');
    final last = dot > comma ? dot : comma;
    if (last >= 0) {
      final mark = text[last];
      final isMixed = dot >= 0 && comma >= 0;
      final repeats = text.indexOf(mark) != last;
      final looksGrouped = text.length - last - 1 == 3 && last <= 3 && text[0] != '0';
      final isDecimal = isMixed ? !repeats : !repeats && !looksGrouped;
      final whole = text.substring(0, last).replaceAll(RegExp('[.,]'), '');
      final rest = text.substring(last + 1);
      text = isDecimal ? '$whole.${rest.isEmpty ? '0' : rest}' : '$whole$rest';
    }

    final value = double.tryParse(text);
    if (value == null) return null;
    final rounded = (value * 100).roundToDouble() / 100;
    return isNegative ? -rounded : rounded;
  }

  static final _yearFirst = RegExp(r'(?<!\d)(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})(?!\d)');
  static final _yearLast = RegExp(r'(?<!\d)(\d{1,2})[-/.](\d{1,2})[-/.](\d{4}|\d{2})(?!\d)');
  static final _clock = RegExp(r'(?<!\d)(\d{1,2}):(\d{2})(?::\d{2})?\s*(am|pm|sa|ch)?', caseSensitive: false);

  /// 03/04 đọc kiểu nào cũng được, nên phải nhìn cả cột: có dòng nào "12/25" thì cả file
  /// ghi tháng trước.
  static bool _isMonthFirst(List<Object?> cells) {
    var monthFirst = false;
    for (final cell in cells.whereType<String>()) {
      final match = _yearFirst.hasMatch(cell) ? null : _yearLast.firstMatch(cell);
      if (match == null) continue;
      if (int.parse(match.group(1)!) > 12) return false;
      if (int.parse(match.group(2)!) > 12) monthFirst = true;
    }
    return monthFirst;
  }

  static DateTime? parseDate(Object? cell, {required bool monthFirst, required DateTime now}) {
    if (cell is DateTime) return _atTime(cell.year, cell.month, cell.day, cell.hour, cell.minute, now);
    // Ô ngày mà người dùng để định dạng "Chung" thì chỉ còn số thứ tự ngày.
    if (cell is num) {
      return cell < 20000 || cell > 80000
          ? null
          : parseDate(XlsxReader.dateFromSerial(cell), monthFirst: monthFirst, now: now);
    }
    if (cell is! String) return null;

    final int year, month, day;
    if (_yearFirst.firstMatch(cell) case final match?) {
      (year, month, day) =
          (int.parse(match.group(1)!), int.parse(match.group(2)!), int.parse(match.group(3)!));
    } else if (_yearLast.firstMatch(cell) case final match?) {
      final (first, second) = (int.parse(match.group(1)!), int.parse(match.group(2)!));
      final givenYear = int.parse(match.group(3)!);
      year = givenYear < 100 ? 2000 + givenYear : givenYear;
      (month, day) = monthFirst ? (first, second) : (second, first);
    } else {
      return null;
    }

    final clock = _clock.firstMatch(cell);
    var hour = int.tryParse(clock?.group(1) ?? '') ?? 0;
    final half = clock?.group(3)?.toLowerCase();
    if ((half == 'pm' || half == 'ch') && hour < 12) hour += 12;
    if ((half == 'am' || half == 'sa') && hour == 12) hour = 0;
    return _atTime(year, month, day, hour, int.tryParse(clock?.group(2) ?? '') ?? 0, now);
  }

  /// Không ghi giờ thì đặt giữa trưa để đổi múi giờ không nhảy ngày; riêng hôm nay lấy giờ
  /// hiện tại, không thì buổi sáng nhập vào thành giao dịch tương lai.
  static DateTime? _atTime(int year, int month, int day, int hour, int minute, DateTime now) {
    if (year < 1990 || year > 2100 || hour > 23 || minute > 59) return null;
    final date = DateTime(year, month, day);
    if (date.month != month || date.day != day) return null;
    if (hour != 0 || minute != 0) return DateTime(year, month, day, hour, minute);

    final noon = DateTime(year, month, day, 12);
    final isToday = year == now.year && month == now.month && day == now.day;
    return isToday && noon.isAfter(now) ? now : noon;
  }
}
