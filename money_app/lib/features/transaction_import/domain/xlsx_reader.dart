import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Đọc trang tính đầu tiên có dữ liệu của file .xlsx.
///
/// Ngày trong Excel chỉ là số ngày kể từ 1900, biết là ngày nhờ định dạng của ô, nên phải
/// đọc cả bảng định dạng.
class XlsxReader {
  const XlsxReader._();

  static const _unreadable =
      FormatException('Không đọc được file Excel này. Hãy mở bằng Excel rồi lưu lại.');

  /// File nén vài MB có thể bung ra hàng GB và làm treo máy.
  static const _maxUnpacked = 150 * 1024 * 1024;

  static const _maxRows = 100000;

  static List<List<Object?>> read(Uint8List bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      if (archive.files.fold<int>(0, (sum, f) => sum + f.size) > _maxUnpacked) {
        throw const FormatException('File Excel quá lớn. Hãy tách thành nhiều file.');
      }

      XmlElement? open(String path) {
        final file = archive.findFile(path);
        return file == null
            ? null
            : XmlDocument.parse(utf8.decode(file.content as List<int>)).rootElement;
      }

      final workbook = open('xl/workbook.xml');
      if (workbook == null) throw _unreadable;

      final targets = {
        for (final r in open('xl/_rels/workbook.xml.rels')?.childElements ?? const <XmlElement>[])
          r.getAttribute('Id'): r.getAttribute('Target') ?? '',
      };
      final shared = [
        for (final item in open('xl/sharedStrings.xml')?.childElements ?? const <XmlElement>[])
          _text(item),
      ];
      final dateStyles = _dateStyles(open('xl/styles.xml'));
      final starts1904 = workbook.descendantElements.any((e) =>
          e.name.local == 'workbookPr' &&
          const {'1', 'true'}.contains(e.getAttribute('date1904')));

      for (final sheet in workbook.descendantElements.where((e) => e.name.local == 'sheet')) {
        final id = sheet.attributes
            .where((a) => a.name.local == 'id' && a.name.prefix != null)
            .firstOrNull
            ?.value;
        final target = targets[id];
        if (target == null) continue;

        final root = open(target.startsWith('/') ? target.substring(1) : 'xl/$target');
        final rows = root == null
            ? const <List<Object?>>[]
            : _rows(root, shared, dateStyles, starts1904);
        if (rows.isNotEmpty) return rows;
      }
      throw const FormatException('File Excel không có dữ liệu.');
    } on XmlException {
      throw _unreadable;
    } on ArchiveException {
      throw _unreadable;
    } on RangeError {
      throw _unreadable;
    }
  }

  static List<List<Object?>> _rows(
      XmlElement sheet, List<String> shared, Set<int> dateStyles, bool starts1904) {
    final data = sheet.childElements.where((e) => e.name.local == 'sheetData').firstOrNull;
    final rows = <List<Object?>>[];

    for (final row in data?.childElements ?? const <XmlElement>[]) {
      final cells = <Object?>[];
      for (final cell in row.childElements.where((e) => e.name.local == 'c')) {
        // Ô trống không được ghi vào file, nên vị trí phải lấy từ tên ô ("C5").
        final column = _columnOf(cell.getAttribute('r')) ?? cells.length;
        if (column > 200) continue;
        while (cells.length <= column) {
          cells.add(null);
        }
        cells[column] = _value(cell, shared, dateStyles, starts1904);
      }
      if (cells.every((c) => c == null)) continue;
      // Dòng trống không có trong file; chèn lại để số dòng khớp với Excel.
      final line = int.tryParse(row.getAttribute('r') ?? '') ?? 0;
      while (rows.length < line - 1 && rows.length < _maxRows) {
        rows.add(const []);
      }
      rows.add(cells);
    }
    return rows;
  }

  static Object? _value(
      XmlElement cell, List<String> shared, Set<int> dateStyles, bool starts1904) {
    String? child(String name) {
      final element = cell.childElements.where((e) => e.name.local == name).firstOrNull;
      return element == null ? null : _text(element);
    }

    final type = cell.getAttribute('t');
    if (type == 'inlineStr') return child('is');

    final raw = child('v');
    if (raw == null || raw.isEmpty) return null;

    switch (type) {
      case 's':
        final index = int.tryParse(raw);
        return index == null || index >= shared.length ? null : shared[index];
      case 'str' || 'b':
        return raw;
      case 'd':
        return DateTime.tryParse(raw);
      case 'e':
        return null;
    }

    final number = num.tryParse(raw);
    if (number == null) return raw;
    final style = int.tryParse(cell.getAttribute('s') ?? '') ?? 0;
    return dateStyles.contains(style)
        ? dateFromSerial(starts1904 ? number + 1462 : number)
        : number;
  }

  static DateTime dateFromSerial(num serial) {
    final days = serial.floor();
    final seconds = ((serial - days) * 86400).round();
    return DateTime(1899, 12, 30 + days, 0, 0, seconds);
  }

  static Set<int> _dateStyles(XmlElement? styles) {
    if (styles == null) return const {};

    final custom = <int, String>{
      for (final e in styles.descendantElements.where((e) => e.name.local == 'numFmt'))
        int.tryParse(e.getAttribute('numFmtId') ?? '') ?? -1: e.getAttribute('formatCode') ?? '',
    };
    bool isDate(int id) {
      if (custom[id] case final code?) {
        // Bỏ chữ trong ngoặc trước: "[Red]" có chữ d, còn "đ" hay "VND" là đơn vị tiền.
        final bare = code.replaceAll(RegExp(r'"[^"]*"|\[[^\]]*\]|\\.'), '').toLowerCase();
        return RegExp(r'd{1,4}|yy').hasMatch(bare) && !bare.contains('vnd');
      }
      return (id >= 14 && id <= 17) || id == 22 || (id >= 27 && id <= 36) || (id >= 50 && id <= 58);
    }

    final formats = styles.childElements.where((e) => e.name.local == 'cellXfs').firstOrNull;
    return {
      for (final (index, xf) in (formats?.childElements ?? const <XmlElement>[]).indexed)
        if (isDate(int.tryParse(xf.getAttribute('numFmtId') ?? '') ?? 0)) index,
    };
  }

  /// Chữ có định dạng bị cắt thành nhiều đoạn `t`; `rPh` là phiên âm, không phải nội dung.
  static String _text(XmlElement element) {
    if (element.name.local == 'v') return element.innerText;
    final buffer = StringBuffer();
    for (final child in element.childElements) {
      if (child.name.local == 't') buffer.write(child.innerText);
      if (child.name.local == 'r') buffer.write(_text(child));
    }
    return buffer.toString();
  }

  static int? _columnOf(String? reference) {
    if (reference == null) return null;
    var column = 0;
    for (final unit in reference.toUpperCase().codeUnits) {
      if (unit < 65 || unit > 90) break;
      column = column * 26 + unit - 64;
    }
    return column == 0 ? null : column - 1;
  }
}
