/// Đọc CSV, tự nhận dấu ngăn cột: Excel bản tiếng Việt xuất bằng dấu chấm phẩy.
class CsvReader {
  const CsvReader._();

  static List<List<String>> read(String text) {
    final separator = _separatorOf(text);
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var quoted = false;

    void endField() {
      row.add(field.toString());
      field.clear();
    }

    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      if (quoted) {
        if (char != '"') {
          field.write(char);
        } else if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else if (char == '"' && field.isEmpty) {
        quoted = true;
      } else if (char == separator) {
        endField();
      } else if (char == '\n' || char == '\r') {
        if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        endField();
        rows.add(row);
        row = [];
      } else {
        field.write(char);
      }
    }
    if (field.isNotEmpty || row.isNotEmpty) {
      endField();
      rows.add(row);
    }
    return rows;
  }

  static String _separatorOf(String text) {
    final counts = {',': 0, ';': 0, '\t': 0};
    var quoted = false;
    var lines = 0;
    for (var i = 0; i < text.length && lines < 20; i++) {
      final char = text[i];
      if (char == '"') quoted = !quoted;
      if (quoted) continue;
      if (char == '\n') lines++;
      if (counts.containsKey(char)) counts[char] = counts[char]! + 1;
    }
    // Số tiền "35,5" cũng có dấu phẩy, nên có chấm phẩy hay tab đều đặn thì ưu tiên chúng.
    if (counts['\t']! >= lines && counts['\t']! > 0) return '\t';
    if (counts[';']! >= lines && counts[';']! > 0) return ';';
    return ',';
  }
}
