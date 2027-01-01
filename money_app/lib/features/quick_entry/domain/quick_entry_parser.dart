import '../../../core/locale/app_text.dart';
import 'local_entry_rules.dart';
import 'quick_entry.dart';
import 'quick_entry_languages.dart';

/// Đọc câu kiểu "cà phê 35k hôm qua". Hàm thuần, chạy tại máy nên không cần mạng.
class QuickEntryParser {
  const QuickEntryParser._();

  static const _start = r'(?<![\p{L}\d.,/])';
  static const _end = r'(?![\p{L}\d])';

  // Dài đứng trước ngắn: "tr" đứng trước thì "triệu" bị cắt thành "tr" + "iệu".
  static final _withUnit = _regex(
    '$_start(\\d+(?:[.,]\\d+)*)\\s*'
    '(nghìn|nghin|ngàn|ngan|triệu|trieu|đồng|dong|vnd|usd|eur|gbp|dollars?|bucks?|euros?|pounds?|quid'
    '|tỷ|tỉ|ty|tr|củ|k|đ|d|[\$€£])'
    '(?:(\\d{1,3})|\\s*(rưỡi|ruoi))?$_end',
  );
  // "$12.50", "£1.5k". "m" chỉ là triệu khi đứng sau ký hiệu tiền: "vải 5m" là năm mét.
  static final _symbolFirst = _regex('$_start[a-z]{0,2}[\$€£¥₹]\\s*(\\d+(?:[.,]\\d+)*)(k|m)?$_end');
  static final _bare = _regex('$_start(\\d+(?:[.,]\\d+)*)(?![\\p{L}\\d/])');

  static final _relativeDay = _regex(
    '$_start(?:(hôm|hom)\\s+(nay|qua|kia)|(sáng|trưa|chiều|tối)\\s+qua)$_end',
  );
  static final _englishDay = _regex(
      '$_start(?:(today)|((?:the\\s+)?day\\s+before\\s+yesterday)|yesterday|last\\s+night)$_end');
  static const _englishWeekdays = [
    'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday',
  ];
  static final _englishWeekday =
      _regex('$_start(?:on\\s+|(last)\\s+)?(${_englishWeekdays.join('|')})$_end');
  // Chỉ nhận "thứ" có dấu: "thu 2 triệu" là thu nhập, không phải thứ Hai.
  static final _weekday = _regex('$_start(?:thứ\\s*([2-7])|(chủ nhật))$_end');
  static final _calendarDay = _regex(
    '(?<![\\p{L}\\d/])(\\d{1,2})/(\\d{1,2})(?:/(\\d{4}))?(?![\\p{L}\\d/])',
  );

  static const _name = r'(\p{L}+(?:\s+\p{L}+){0,3}?)';
  static const _reason = r'(?:\s+for\s.*)?$';
  static final _debts = <(RegExp, String)>[
    (_regex('^cho\\s+$_name\\s+(?:vay|mượn|muon)$_end'), 'Cho vay'),
    (_regex('^cho\\s+(?:vay|mượn|muon)\\s+$_name\$'), 'Cho vay'),
    (_regex('^(?:trả|tra)\\s+(?:nợ|no)\\s+(?:cho\\s+)?$_name\$'), 'Trả nợ'),
    (_regex('^(?:thu|đòi)\\s+(?:nợ|no)\\s+(?:của\\s+)?$_name\$'), 'Thu nợ'),
    (_regex('^$_name\\s+(?:trả|tra)\\s+(?:nợ|no)$_end'), 'Thu nợ'),
    (_regex('^(?:đi\\s+)?(?:vay|mượn|muon)\\s+(?:của\\s+)?$_name\$'), 'Đi vay'),
    (_regex('^(?:i\\s+)?(?:lent|lend|loaned)\\s+(?:to\\s+)?$_name$_reason'), 'Cho vay'),
    (_regex('^(?:i\\s+)?borrow(?:ed)?\\s+(?:money\\s+)?from\\s+$_name$_reason'), 'Đi vay'),
    (_regex('^(?:i\\s+)?(?:repaid|repay|paid\\s+back|pay\\s+back)\\s+$_name$_reason'), 'Trả nợ'),
    (_regex('^(?:i\\s+)?(?:paid|pay)\\s+$_name\\s+back$_reason'), 'Trả nợ'),
    (_regex('^$_name\\s+(?:paid\\s+(?:me\\s+)?back|repaid(?:\\s+me)?)$_reason'), 'Thu nợ'),
  ];

  static RegExp _regex(String pattern) =>
      RegExp(pattern, unicode: true, caseSensitive: false);

  /// [language] bỏ trống thì theo ngôn ngữ đang chọn; câu tiếng Việt và tiếng Anh thì lúc nào cũng đọc được.
  /// [monthFirst]: "3/14" là 14 tháng 3, theo kiểu ngày người dùng chọn.
  static QuickEntry parse(
    String text, {
    required DateTime now,
    String currency = 'VND',
    bool monthFirst = false,
    String? language,
  }) {
    final code = language ?? appText.localeName;
    final local = LocalEntryRules.of(code);
    // Bỏ ngày trước: "15/12" mà đọc sau thì 12 bị coi là số tiền.
    final (withoutDate, date) = _takeDate(local?.prepare(text) ?? text, now, monthFirst, local);
    final (rest, amount, currencies) = _takeAmount(withoutDate, currency, local);
    final trimmed = rest
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[\s,.;:\-]+|[\s,.;:\-]+$'), '');
    // "café por 4 €" còn lại "café por".
    final note = local == null ? trimmed : trimmed.replaceFirst(local.dangling, '');

    for (final (pattern, category) in [...?local?.debts, ..._debts]) {
      if (pattern.firstMatch(note)?.group(1) case final person?) {
        return QuickEntry(
          amount: amount,
          currencies: currencies,
          date: date,
          note: _capitalize(note, code),
          debtCategory: category,
          person: (local?.nameOf(person) ?? person).split(' ').map((part) => _capitalize(part, code)).join(' '),
        );
      }
    }

    return QuickEntry(amount: amount, currencies: currencies, date: date, note: _capitalize(note, code));
  }

  static final _typedCurrencies = [
    for (final (pattern, codes) in quickEntryCurrencies)
      (_regex('(?<!\\p{L})(?:$pattern)(?!\\p{L})'), codes),
  ];

  /// [money] là đoạn số tiền trong câu: "40 €", "R\$ 20".
  static List<String> _currenciesIn(String money) {
    final text = money.replaceAllMapped(_regex(r'(\d)\s*[km](?!\p{L})'), (m) => '${m[1]} ');
    return _typedCurrencies.where((item) => item.$1.hasMatch(text)).firstOrNull?.$2 ?? const [];
  }

  static const _spacedNumber = r'\d{1,3}(?:\s\d{3})+(?:[.,]\d+)?(?!\d)|\d+(?:[.,]\d+)*';
  static final _symbolPatterns = <String, RegExp>{};

  /// "40 zł", "Rp 50.000", "1 500 руб": ký hiệu tiền của mọi nước, câu viết bằng thứ tiếng nào cũng nhận.
  static RegExp _symbolAmount(String currency) {
    final own = quickEntrySymbolsByWallet[currency];
    final also = own == null ? '' : '|$own';
    return _symbolPatterns.putIfAbsent(
      also,
      () => _regex(
        '$_start(?:(?:$quickEntrySymbolsBefore$also)\\s*(\\d+(?:[.,]\\d+)*)(k|m)?'
        '|($_spacedNumber)\\s*(k)?\\s*(?:$quickEntrySymbolsAfter$also))$_end',
      ),
    );
  }

  /// Tiếng Thổ: "i" viết hoa là "İ".
  static String _capitalize(String text, String language) => text.isEmpty
      ? text
      : (language == 'tr' && text[0] == 'i' ? 'İ' : text[0].toUpperCase()) + text.substring(1);

  static (String, DateTime) _takeDate(
    String text,
    DateTime now,
    bool monthFirst,
    LocalEntryRules? local,
  ) {
    DateTime daysAgo(int days) =>
        DateTime(now.year, now.month, now.day - days, now.hour, now.minute, now.second);
    String without(Match match) => text.replaceRange(match.start, match.end, ' ');
    DateTime? calendarDay(int day, int month, String? year) {
      DateTime at(int year) => DateTime(year, month, day, now.hour, now.minute, now.second);
      bool isReal(DateTime date) => date.day == day && date.month == month;

      // Người Thái ghi năm Phật lịch: 2568 là 2025.
      final typedYear = int.parse(year ?? '0');
      var date = at(year == null ? now.year : (typedYear > 2400 ? typedYear - 543 : typedYear));
      // Không ghi năm thì hiểu là lần gần nhất đã qua: đầu tháng 1 ghi bù cho 28/12.
      if (isReal(date) && year == null && date.isAfter(now)) date = at(now.year - 1);
      return isReal(date) ? date : null;
    }

    final found = local?.takeDate(
      text,
      now: now,
      monthFirst: monthFirst,
      daysAgo: daysAgo,
      calendarDay: calendarDay,
    );
    if (found != null) return found;

    if (_relativeDay.firstMatch(text) case final match?) {
      final days = switch (match.group(2)?.toLowerCase()) {
        'nay' => 0,
        'kia' => 2,
        _ => 1,
      };
      return (without(match), daysAgo(days));
    }

    if (_englishDay.firstMatch(text) case final match?) {
      final days = match.group(1) != null ? 0 : (match.group(2) != null ? 2 : 1);
      return (without(match), daysAgo(days));
    }

    if (_englishWeekday.firstMatch(text) case final match?) {
      final weekday = _englishWeekdays.indexOf(match.group(2)!.toLowerCase()) + 1;
      final days = (now.weekday - weekday) % 7;
      return (without(match), daysAgo(days == 0 && match.group(1) != null ? 7 : days));
    }

    if (_weekday.firstMatch(text) case final match?) {
      final number = match.group(1);
      final weekday = number == null ? DateTime.sunday : int.parse(number) - 1;
      // Đúng hôm nay là thứ đó thì là hôm nay, còn lại là lần gần nhất đã qua.
      return (without(match), daysAgo((now.weekday - weekday) % 7));
    }

    if (_calendarDay.firstMatch(text) case final match?) {
      final day = int.parse(match.group(monthFirst ? 2 : 1)!);
      final month = int.parse(match.group(monthFirst ? 1 : 2)!);
      final date = calendarDay(day, month, match.group(3));
      if (date != null) return (without(match), date);
    }

    return (text, now);
  }

  static (String, double, List<String>) _takeAmount(
    String text,
    String currency,
    LocalEntryRules? local,
  ) {
    (String, double, List<String>) result(Match match, double amount) {
      // "8万円": chữ đứng sát ký hiệu thì xét riêng ký hiệu.
      final typed = _currenciesIn(
        local != null && local.language.joined
            ? '${match.group(1) ?? ''} ${match.group(6) ?? ''}'
            : match.group(0)!,
      );
      // Gõ "\$4.50" khi ví đang chọn là ví tiền đồng thì phần lẻ vẫn có nghĩa.
      final isDong = typed.isEmpty ? currency == 'VND' : typed.contains('VND');
      return (
        local?.without(text, match) ?? text.replaceRange(match.start, match.end, ' '),
        isDong ? amount.roundToDouble() : (amount * 100).round() / 100,
        typed,
      );
    }

    // "12块5" là mười hai đồng rưỡi.
    if (local != null && local.language.joined) {
      text = text.replaceAllMapped(
        _regex(r'(\d)\s*([块塊])(\d)[毛角]?(?![\d.,])'),
        (m) => '${m[1]}.${m[3]}${m[2]}',
      );
    }

    final found = local?.takeAmount(text, (text, isScaled) => _number(text, isScaled: isScaled));
    if (found != null) return result(found.$1, found.$2);
    // Tiếng Nhật không có ranh giới từ nên không dùng được các mẫu bên dưới.
    if (local != null && local.language.joined) return (text, 0, const []);

    // Có nhiều số thì số kèm đơn vị mới là tiền ("2 ly cà phê 70k"), không thì lấy số cuối.
    final unitMatch =
        _symbolFirst.allMatches(text).lastOrNull ?? _withUnit.allMatches(text).lastOrNull;
    final typed = _symbolAmount(currency).allMatches(text).lastOrNull;
    if (typed != null && typed.start >= (unitMatch?.start ?? 0)) {
      final scale = switch ((typed.group(2) ?? typed.group(4))?.toLowerCase()) {
        'k' => 1000,
        'm' => 1000000,
        _ => 1,
      };
      return result(typed, _number((typed.group(1) ?? typed.group(3))!, isScaled: scale > 1) * scale);
    }
    final match = unitMatch ??
        (local?.bare ?? _bare).allMatches(text).lastOrNull;
    if (match == null) return (text, 0, const []);

    final hasUnit = match.groupCount > 1;
    final unit = hasUnit ? (match.group(2) ?? '').toLowerCase() : '';
    final scale = switch (unit) {
      'k' || 'nghìn' || 'nghin' || 'ngàn' || 'ngan' => 1e3,
      'tr' || 'triệu' || 'trieu' || 'củ' || 'm' => 1e6,
      'tỷ' || 'tỉ' || 'ty' => 1e9,
      _ => 1.0,
    };

    var amount = _number(match.group(1)!, isScaled: scale > 1) * scale;
    if (match.groupCount > 2 && scale > 1) {
      // "1tr2" là 1,2 triệu, "1tr250" là 1,25 triệu.
      final tail = match.group(3);
      if (tail != null) amount += double.parse('0.$tail') * scale;
      if (match.group(4) != null) amount += scale / 2;
    }

    // "Cà phê 35" là 35 nghìn: không có khoản nào dưới một nghìn đồng.
    if (!hasUnit && currency == 'VND' && amount < 1000) amount *= 1000;

    return result(match, amount);
  }

  /// "35.000" và "1,250,000" là dấu phân cách nghìn; "1,5" là số lẻ.
  static double _number(String source, {required bool isScaled}) {
    final text = source.replaceAll(RegExp(r'\s'), '');
    final groups = text.split(RegExp('[.,]'));
    if (groups.length == 1) return double.parse(text);

    final isGrouped = groups.skip(1).every((g) => g.length == 3) && groups.first.length <= 3;
    // "1.500 triệu" không ai viết để nói một nghìn rưỡi triệu.
    if (isGrouped && !(isScaled && groups.length == 2)) return double.parse(groups.join());

    return double.parse('${groups.take(groups.length - 1).join()}.${groups.last}');
  }
}
