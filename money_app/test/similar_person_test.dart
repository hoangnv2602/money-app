import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/finance/similar_person.dart';

/// Bản web đọc cùng file câu thử này, nên hai bản phải ra cùng kết quả.
void main() {
  test('gợi ý người đã có trong sổ nợ khi tên chỉ lệch đuôi hoặc thiếu dấu', () {
    final cases = jsonDecode(File('../i18n/quick-entry/person-cases.json').readAsStringSync())['cases'] as List;
    for (final row in cases) {
      final found = similarPerson(row[1] as String, (row[2] as List).cast<String>(), language: row[0] as String);
      expect([row[0], row[1], row[2], found], row);
    }
  });
}
