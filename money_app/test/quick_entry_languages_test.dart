import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/quick_entry/domain/category_guesser.dart';
import 'package:money_app/features/quick_entry/domain/quick_entry_parser.dart';
import 'package:money_app/features/quick_entry/domain/quick_entry_wallet.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';

/// Bản web đọc cùng file câu thử này, nên hai bản phải ra cùng kết quả.
void main() {
  final languages =
      jsonDecode(File('../i18n/quick-entry/cases.json').readAsStringSync()) as Map<String, dynamic>;
  final categories = [
    for (final name in [
      'Ăn sáng', 'Ăn uống', 'Đi chợ', 'Di chuyển', 'Mua sắm', 'Hoá đơn & Tiện ích', 'Nhà cửa', 'Sức khoẻ',
      'Giải trí', 'Giáo dục', 'Con cái', 'Đầu tư', 'Lương', 'Thưởng', 'Thu nhập khác',
    ])
      Category(id: name, name: name, icon: 'x', color: '#000000', type: 2, isSystem: true),
  ];

  languages.forEach((language, data) {
    test('ghi nhanh bằng $language', () {
      for (final row in data['cases'] as List) {
        final text = row[0] as String;
        final entry = QuickEntryParser.parse(
          text,
          now: DateTime(2026, 12, 31, 14, 30),
          currency: data['currency'] as String,
          language: language,
        );
        final category = entry.debtCategory ??
            CategoryGuesser.guess(entry.note, categories: categories, history: const [], language: language)?.name;
        final day = entry.date.toIso8601String().substring(0, 10);
        expect([text, entry.amount, day, entry.note, category, entry.person], row);
      }
    });
  });

  test('loại tiền người dùng gõ chọn đúng ví hoặc đem đi quy đổi', () {
    final cases = jsonDecode(File('../i18n/quick-entry/currency-cases.json').readAsStringSync())['cases'] as List;
    for (final row in cases) {
      final wallets = [
        for (final (index, code) in (row[1] as List).indexed)
          Wallet(id: '$index', customerId: 'c', name: '$code', balance: 0, currency: code as String, isDefault: index == 0),
      ];
      final entry = QuickEntryParser.parse(
        row[4] as String,
        now: DateTime(2026, 12, 31, 14, 30),
        currency: wallets.first.currency,
        language: row[0] as String,
      );
      final target = walletForCurrency(
        entry.currencies,
        current: wallets.first,
        wallets: wallets,
        keep: row[2] as bool,
        home: row[3] as String,
      );
      expect([...(row as List).take(5), entry.amount, target.wallet.currency, target.from], row);
    }
  });
}
