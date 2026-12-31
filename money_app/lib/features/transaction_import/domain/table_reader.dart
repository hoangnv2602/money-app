import 'dart:convert';
import 'dart:typed_data';

import 'csv_reader.dart';
import 'xlsx_reader.dart';

/// Mở file người dùng chọn thành bảng. Ô là `String`, `num`, `DateTime` hoặc null.
class TableReader {
  const TableReader._();

  static const maxBytes = 10 * 1024 * 1024;

  /// Ném [FormatException] kèm câu tiếng Việt hiện thẳng cho người dùng được.
  static List<List<Object?>> read(Uint8List bytes) {
    if (bytes.isEmpty) throw const FormatException('File trống.');
    if (bytes.length > maxBytes) {
      throw const FormatException('File quá lớn (tối đa 10 MB). Hãy tách thành nhiều file.');
    }

    // Nhận dạng theo nội dung: file tải từ web hay bị đổi đuôi hoặc mất đuôi.
    final rows = _startsWith(bytes, const [0x50, 0x4B])
        ? XlsxReader.read(bytes)
        : _startsWith(bytes, const [0xD0, 0xCF, 0x11, 0xE0])
            ? throw const FormatException(
                'File Excel đời cũ (.xls) hoặc có đặt mật khẩu thì chưa đọc được. '
                'Hãy mở bằng Excel rồi lưu lại thành .xlsx hoặc .csv.')
            : CsvReader.read(_decode(bytes));

    if (rows.every(isBlank)) throw const FormatException('File không có dữ liệu.');
    return rows;
  }

  /// Dòng trống vẫn được giữ lại, để số dòng báo lỗi khớp với số dòng người dùng thấy.
  static bool isBlank(List<Object?> row) => row.every((c) => c == null || '$c'.trim().isEmpty);

  static bool _startsWith(Uint8List bytes, List<int> magic) =>
      bytes.length >= magic.length &&
      Iterable<int>.generate(magic.length).every((i) => bytes[i] == magic[i]);

  static String _decode(Uint8List bytes) {
    // "Unicode Text" của Excel là UTF-16.
    if (_startsWith(bytes, const [0xFF, 0xFE])) return _utf16(bytes, Endian.little);
    if (_startsWith(bytes, const [0xFE, 0xFF])) return _utf16(bytes, Endian.big);

    try {
      final text = utf8.decode(bytes);
      return text.startsWith('\uFEFF') ? text.substring(1) : text;
    } on FormatException {
      // Đoán bảng mã khác thì chữ có dấu thành ký tự lạ rồi nằm luôn trong ghi chú.
      throw const FormatException(
          'Không đọc được chữ trong file. Hãy lưu lại thành .xlsx hoặc "CSV UTF-8".');
    }
  }

  static String _utf16(Uint8List bytes, Endian endian) {
    final data = ByteData.sublistView(bytes);
    return String.fromCharCodes(
        [for (var i = 2; i + 1 < bytes.length; i += 2) data.getUint16(i, endian)]);
  }
}
