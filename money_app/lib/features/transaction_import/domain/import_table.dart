import '../../../core/utils/vietnamese_text.dart';
import 'import_field.dart';
import '../../../core/locale/app_text.dart';
import '../../transaction/domain/services/transaction_csv_exporter.dart';

/// Bảng đã biết dòng tiêu đề nằm đâu và cột nào là gì.
class ImportTable {
  final List<String> headers;
  final List<List<Object?>> rows;

  /// Số thứ tự của dòng dữ liệu đầu tiên trong file, để báo lỗi đúng dòng.
  final int firstLine;
  final Map<ImportField, int> columns;

  const ImportTable({
    required this.headers,
    required this.rows,
    required this.firstLine,
    required this.columns,
  });

  bool get isReady =>
      columns.containsKey(ImportField.date) &&
      (columns.containsKey(ImportField.amount) ||
          columns.containsKey(ImportField.moneyIn) ||
          columns.containsKey(ImportField.moneyOut));

  /// Phần mềm khác hay chèn tên báo cáo lên trên, nên tìm dòng tiêu đề trong 20 dòng đầu.
  factory ImportTable.detect(List<List<Object?>> table) {
    var headerIndex = -1;
    var columns = const <ImportField, int>{};
    for (var i = 0; i < table.length && i < 20; i++) {
      final found = _match(table[i]);
      if (found.length >= 2 && found.length > columns.length) {
        headerIndex = i;
        columns = found;
      }
    }

    final width = table.fold(0, (w, r) => r.length > w ? r.length : w);
    final header = headerIndex < 0 ? const <Object?>[] : table[headerIndex];
    return ImportTable(
      headers: [
        for (var i = 0; i < width; i++)
          i < header.length && '${header[i] ?? ''}'.trim().isNotEmpty
              ? '${header[i]}'.trim()
              : appText.importColumn(i + 1),
      ],
      rows: table.sublist(headerIndex + 1),
      firstLine: headerIndex + 2,
      columns: columns,
    );
  }

  ImportTable withColumn(ImportField field, int? column) => ImportTable(
        headers: headers,
        rows: rows,
        firstLine: firstLine,
        columns: {
          for (final MapEntry(:key, :value) in columns.entries)
            if (key != field && value != column) key: value,
          field: ?column,
        },
      );

  static Map<ImportField, int> _match(List<Object?> row) {
    final names = [for (final cell in row) cell is String ? normalize(cell) : ''];
    final found = <ImportField, int>{};
    for (final field in ImportField.values) {
      for (final name in [...field.names, _ownHeader(field)]) {
        final index = name.isEmpty ? -1 : names.indexOf(name);
        if (index >= 0 && !found.containsValue(index)) {
          found[field] = index;
          break;
        }
      }
    }
    // Đã có một cột số tiền thì "Thu"/"Chi" là thứ khác (tổng, cờ đánh dấu).
    if (found.containsKey(ImportField.amount)) {
      found
        ..remove(ImportField.moneyIn)
        ..remove(ImportField.moneyOut);
    }
    return found;
  }

  /// Tên cột trong file chính app này xuất ra, ở thứ tiếng đang dùng.
  static String _ownHeader(ImportField field) {
    const exported = [
      ImportField.date,
      ImportField.wallet,
      ImportField.type,
      ImportField.category,
      ImportField.amount,
      ImportField.currency,
      ImportField.note,
      ImportField.person,
      ImportField.dueDate,
    ];
    final index = exported.indexOf(field);
    return index < 0 ? '' : normalize(TransactionCsvExporter.header[index]);
  }

  /// "Số tiền (VND)" thành "so tien".
  static String normalize(String text) => VietnameseText.fold(text)
      .replaceAll(RegExp(r'\([^)]*\)'), ' ')
      .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true), ' ')
      .trim();
}
