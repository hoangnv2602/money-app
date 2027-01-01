import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/quick_entry/domain/category_guesser.dart';
import 'package:money_app/features/quick_entry/domain/quick_entry_parser.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';

void main() {
  // Thứ Năm.
  final now = DateTime(2026, 12, 31, 14, 30);

  double amount(String text, {String currency = 'VND'}) =>
      QuickEntryParser.parse(text, now: now, currency: currency).amount;
  DateTime day(String text) {
    final date = QuickEntryParser.parse(text, now: now).date;
    return DateTime(date.year, date.month, date.day);
  }

  test('đọc đúng các cách viết số tiền', () {
    const cases = {
      'cà phê 35k': 35000,
      'cà phê 35 K': 35000,
      'cà phê 35': 35000,
      'cà phê 35.000': 35000,
      'cà phê 35.000đ': 35000,
      'ăn 35 nghìn': 35000,
      'ăn 35 ngàn': 35000,
      'tivi 1,250,000': 1250000,
      'tivi 12.500.000 đồng': 12500000,
      'học phí 1tr5': 1500000,
      'học phí 1tr250': 1250000,
      'học phí 1,5tr': 1500000,
      'học phí 1.5 triệu': 1500000,
      'học phí 2 triệu rưỡi': 2500000,
      'mua đất 1 tỷ 2': 1000000000,
      'mua đất 1,2 tỷ': 1200000000,
      '2 ly cà phê 70k': 70000,
      '50k xăng': 50000,
      'cà phê': 0,
      '': 0,
    };
    for (final MapEntry(key: text, value: expected) in cases.entries) {
      expect(amount(text), expected, reason: text);
    }

    // Ví ngoại tệ thì số trần là chính nó, và giữ số lẻ.
    expect(amount('coffee 4.5', currency: 'USD'), 4.5);
    expect(amount('hotel 120', currency: 'USD'), 120);
    expect(amount('hotel 1,200 usd', currency: 'USD'), 1200);
  });

  group('tiếng Anh', () {
    test('số tiền', () {
      const cases = {
        r'coffee $4.50': 4.5,
        r'coffee $ 4.50 yesterday': 4.5,
        r'2 coffees for $9': 9,
        r'rent $1,250': 1250,
        r'rent $1.5k': 1500,
        r'house $1.2m': 1200000,
        'lunch 12 dollars': 12,
        'taxi 15 bucks': 15,
        'book £8': 8,
        'fabric 5m 20': 20,
      };
      for (final MapEntry(key: text, value: expected) in cases.entries) {
        expect(amount(text, currency: 'USD'), expected, reason: text);
      }
    });

    test('ngày', () {
      expect(day('lunch 12 today'), DateTime(2026, 12, 31));
      expect(day('lunch 12 yesterday'), DateTime(2026, 12, 30));
      expect(day('beer 12 last night'), DateTime(2026, 12, 30));
      expect(day('lunch 12 the day before yesterday'), DateTime(2026, 12, 29));
      expect(day('lunch 12 on Monday'), DateTime(2026, 12, 28));
      expect(day('lunch 12 thursday'), DateTime(2026, 12, 31));
      expect(day('lunch 12 last thursday'), DateTime(2026, 12, 24));
      final us = QuickEntryParser.parse('lunch 12 3/14', now: now, currency: 'USD', monthFirst: true);
      expect((us.date.month, us.date.day, us.amount, us.note), (3, 14, 12, 'Lunch'));
    });

    test('vay nợ', () {
      (String?, String?) debt(String text) {
        final entry = QuickEntryParser.parse(text, now: now, currency: 'USD');
        return (entry.debtCategory, entry.person);
      }

      expect(debt(r'lent Ann $20'), ('Cho vay', 'Ann'));
      expect(debt('lent 20 to ann for lunch'), ('Cho vay', 'Ann'));
      expect(debt('borrowed 50 from John Smith yesterday'), ('Đi vay', 'John Smith'));
      expect(debt('paid back Ann 20'), ('Trả nợ', 'Ann'));
      expect(debt('I paid Ann back 20'), ('Trả nợ', 'Ann'));
      expect(debt('Ann paid me back 20'), ('Thu nợ', 'Ann'));
      expect(debt('paid rent 20'), (null, null));
    });
  });

  test('đọc đúng ngày, mặc định là hôm nay', () {
    expect(day('ăn 45k'), DateTime(2026, 12, 31));
    expect(day('ăn 45k hôm qua'), DateTime(2026, 12, 30));
    expect(day('an 45k hom qua'), DateTime(2026, 12, 30));
    expect(day('nhậu tối qua 300k'), DateTime(2026, 12, 30));
    expect(day('ăn 45k hôm kia'), DateTime(2026, 12, 29));
    expect(day('ăn 45k thứ 5'), DateTime(2026, 12, 31));
    expect(day('ăn 45k thứ 6'), DateTime(2026, 12, 25));
    expect(day('ăn 45k chủ nhật'), DateTime(2026, 12, 27));
    expect(day('ăn 45k 15/12'), DateTime(2026, 12, 15));
    expect(day('ăn 45k 1/6/2025'), DateTime(2025, 6, 1));
    expect(day('mua quà 45k'), DateTime(2026, 12, 31));
    expect(day('thu 2 triệu'), DateTime(2026, 12, 31));
    // Đầu năm ghi bù cho cuối năm trước.
    expect(QuickEntryParser.parse('ăn 45k 28/12', now: DateTime(2027, 1, 2)).date.year, 2026);
    // Ngày không có thật thì bỏ qua chứ không đoán sang ngày khác.
    expect(day('ăn 45k 31/2'), DateTime(2026, 12, 31));
  });

  test('ghi chú là phần còn lại', () {
    String note(String text) => QuickEntryParser.parse(text, now: now).note;

    expect(note('cà phê 35k hôm qua'), 'Cà phê');
    expect(note('hôm qua, ăn trưa - 45k'), 'Ăn trưa');
    expect(note('2 ly cà phê 70k'), '2 ly cà phê');
  });

  test('câu vay nợ ra đúng chiều và tên người', () {
    (String?, String?) debt(String text) {
      final entry = QuickEntryParser.parse(text, now: now);
      return (entry.debtCategory, entry.person);
    }

    expect(debt('cho Lan vay 500k'), ('Cho vay', 'Lan'));
    expect(debt('cho anh nam mượn 1tr'), ('Cho vay', 'Anh Nam'));
    expect(debt('cho vay Lan 500k'), ('Cho vay', 'Lan'));
    expect(debt('trả nợ Minh 200k'), ('Trả nợ', 'Minh'));
    expect(debt('Lan trả nợ 500k hôm qua'), ('Thu nợ', 'Lan'));
    expect(debt('mượn Minh 2tr'), ('Đi vay', 'Minh'));
    expect(debt('cà phê 35k'), (null, null));
  });

  group('đoán danh mục', () {
    Category category(String name, {int type = 2, bool isSystem = true}) => Category(
        id: name, name: name, icon: 'x', color: '#000000', type: type, isSystem: isSystem);
    final categories = [
      category('Ăn uống'),
      category('Đi chợ'),
      category('Di chuyển'),
      category('Hoá đơn & Tiện ích'),
      category('Con cái'),
      category('Lương', type: 1),
      category('Thú cưng', isSystem: false),
    ];
    Transaction past(String note, String categoryId, int day) => Transaction(
          id: '$day',
          walletId: 'w',
          categoryId: categoryId,
          description: '',
          amount: 1,
          type: TransactionType.expense,
          transactionDate: DateTime(2026, 12, day),
          note: note,
          createdAt: now,
        );
    String? guess(String note, [List<Transaction> history = const []]) =>
        CategoryGuesser.guess(note, categories: categories, history: history)?.name;

    test('theo tên và từ khoá, có dấu hay không dấu', () {
      expect(guess('Cà phê'), 'Ăn uống');
      expect(guess('ca phe'), 'Ăn uống');
      expect(guess('Đổ xăng'), 'Di chuyển');
      expect(guess('Tiền nước'), 'Hoá đơn & Tiện ích');
      expect(guess('Đi chợ'), 'Đi chợ');
      expect(guess('Lương tháng 12'), 'Lương');
      expect(guess('thú cưng'), 'Thú cưng');
      expect(guess('Uber to work'), 'Di chuyển');
      expect(guess('Groceries'), 'Đi chợ');
      expect(guess('Salary'), 'Lương');
      expect(guess('Gas station'), 'Di chuyển');
    });

    test('danh mục tự tạo trùng từ khoá của danh mục có sẵn thì danh mục tự tạo thắng', () {
      final own = category('Cà phê', isSystem: false);
      for (final list in [
        [...categories, own],
        [own, ...categories],
      ]) {
        String? pick(String note) =>
            CategoryGuesser.guess(note, categories: list, history: const [])?.name;
        expect(pick('cà phê với khách'), 'Cà phê');
        expect(pick('ăn trưa'), 'Ăn uống');
      }
    });

    test('không nhận một phần của từ, không chắc thì để trống', () {
      expect(guess('Căng tin'), isNull);
      expect(guess('Linh tinh'), isNull);
      expect(guess(''), isNull);
    });

    test('từng ghi y hệt thì theo lần gần nhất, thắng cả từ khoá', () {
      final history = [past('Cà phê', 'Ăn uống', 1), past('cà phê', 'Con cái', 5)];

      expect(guess('Cà phê', history), 'Con cái');
      expect(guess('Cắt lông Mực', [past('cắt lông cho Mực', 'Thú cưng', 1)]), 'Thú cưng');
    });
  });
}
