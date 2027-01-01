import 'quick_entry_language.dart';
import 'quick_entry_languages.dart';

/// Biểu thức dựng từ [QuickEntryLanguage]. Bản sao của `compile` trong `quickEntry.ts` bên web.
class LocalEntryRules {
  final QuickEntryLanguage language;
  final List<(RegExp, int)> _days;
  final RegExp _weekday;
  final RegExp? _monthName;
  final RegExp _dayMonth;
  final RegExp? _dotted;
  final RegExp _amount;
  final RegExp bare;
  final RegExp dangling;
  final List<(RegExp, String)> debts;
  final List<(RegExp, num)> _scales;

  LocalEntryRules._(
    this.language,
    this._days,
    this._weekday,
    this._monthName,
    this._dayMonth,
    this._dotted,
    this._amount,
    this.bare,
    this.dangling,
    this.debts,
    this._scales,
  );

  static final _cache = <String, LocalEntryRules?>{};

  /// Null là thứ tiếng chưa có từ vựng riêng.
  static LocalEntryRules? of(String code) =>
      _cache.putIfAbsent(code, () => quickEntryLanguages[code] == null ? null : _build(quickEntryLanguages[code]!));

  static const _start = r'(?<![\p{L}\d.,/])';
  static const _never = '(?!)';
  static RegExp _regex(String pattern) => RegExp(pattern, unicode: true, caseSensitive: false);

  static final _japaneseDate = _regex(
    r'(?<![\d/])(?:(\d{4})\s*[年/]\s*)?(\d{1,2})\s*(?:月\s*(\d{1,2})\s*日|/\s*(\d{1,2}))(?![\d/])の?',
  );
  // "8万5千円", "1万2000円", "1.5万", "¥850".
  static final _japaneseAmount = _regex(
    r'([¥$€£])?\s*(\d[\d,]*(?:\.\d+)?)(?:\s*(万|千)(?:(\d[\d,]*)(千)?)?)?\s*(円)?',
  );

  static LocalEntryRules _build(QuickEntryLanguage data) {
    final start = data.joined ? '' : _start;
    final end = data.joined ? '' : r'(?![\p{L}\d])';
    final dayEnd = data.joined ? '(?:の(?:朝|昼|夜)?)?' : end;
    final gap = data.joined ? r'\s*' : r'\s+';
    final before = data.joined ? '' : '(?:(?:${data.before})\\s+)?';
    final number = data.spaced
        ? r'\d{1,3}(?:\s\d{3})+(?:[.,]\d+)?(?!\d)|\d+(?:[.,]\d+)*'
        : r'\d+(?:[.,]\d+)*';
    String anyOf(List<String> list) => list.map((item) => '($item)').join('|');
    String orNever(String pattern) => pattern.isEmpty ? _never : pattern;

    return LocalEntryRules._(
      data,
      [for (final [pattern, days] in data.days) (_regex('$start(?:$pattern)$dayEnd'), days as int)],
      _regex(
        '$start$before(?:(${orNever(data.lastBefore)})$gap)?(?:${anyOf(data.weekdays)})'
        '(?:$gap(${orNever(data.lastAfter)}))?$dayEnd',
      ),
      data.months.isEmpty
          ? null
          : _regex(
              '$start$before(\\d{1,2})(?:er|\\.|º)?\\s+(?:de\\s+)?(?:${anyOf(data.months)})'
              '(?:\\s+(?:de\\s+)?(20\\d{2}))?$end',
            ),
      _regex('(?<![\\p{L}\\d/.,])$before(\\d{1,2})/(\\d{1,2})(?:/(\\d{4}))?(?![\\p{L}\\d/])'),
      data.dotted ? _regex('$_start$before(\\d{1,2})\\.(\\d{1,2})\\.(\\d{4})?(?!\\d)') : null,
      _regex(
        '$_start(?:[a-z]{0,2}[\$€£]\\s*|s/\\.?\\s*)?($number)\\s*(?:€(\\d{2})'
        '|(${[...data.scales.keys, 'k'].join('|')})(?:\\s*(?:de\\s+)?(?:${data.money}))?'
        '|(?:${data.money}))$end',
      ),
      _regex('$_start(?:s/\\.?\\s*)?($number)(?![\\p{L}\\d/])'),
      _regex(data.joined ? '(?:${data.dangling})\$' : '\\s+(?:${data.dangling})\$'),
      [for (final (pattern, name) in data.debts) (_regex(pattern), name)],
      [for (final MapEntry(:key, :value) in data.scales.entries) (_regex('^(?:$key)\$'), value)],
    );
  }

  /// Chữ số và ký hiệu rộng của bàn phím Nhật: "８５０" thành "850".
  String prepare(String text) => !language.joined
      ? text
      : String.fromCharCodes([
          for (final code in text.runes)
            if (code >= 0xff01 && code <= 0xff5e)
              code - 0xfee0
            else if (code == 0xffe5)
              0xa5
            else if (code == 0x3000)
              0x20
            else
              code,
        ]);

  String _without(String text, Match match) =>
      text.replaceRange(match.start, match.end, language.joined ? '' : ' ');

  /// Câu đã bỏ ngày và ngày đọc được, null khi không thấy ngày. [calendarDay] trả null nếu ngày không có thật.
  (String, DateTime)? takeDate(
    String text, {
    required DateTime now,
    required bool monthFirst,
    required DateTime Function(int days) daysAgo,
    required DateTime? Function(int day, int month, String? year) calendarDay,
  }) {
    for (final (pattern, days) in _days) {
      if (pattern.firstMatch(text) case final match?) return (_without(text, match), daysAgo(days));
    }

    if (_weekday.firstMatch(text) case final match?) {
      final weekday = _firstGroup(match, 2, 7);
      final days = (now.weekday - weekday) % 7;
      final isLast = match.group(1) != null || match.group(9) != null;
      return (_without(text, match), daysAgo(days == 0 && isLast ? 7 : days));
    }

    final (match, date) = _calendar(text, monthFirst, calendarDay);
    return match == null || date == null ? null : (_without(text, match), date);
  }

  (Match?, DateTime?) _calendar(
    String text,
    bool monthFirst,
    DateTime? Function(int day, int month, String? year) calendarDay,
  ) {
    if (language.joined) {
      final match = _japaneseDate.firstMatch(text);
      if (match == null) return (null, null);
      return (match, calendarDay(int.parse(match.group(3) ?? match.group(4)!), int.parse(match.group(2)!), match.group(1)));
    }
    if (_monthName?.firstMatch(text) case final match?) {
      return (match, calendarDay(int.parse(match.group(1)!), _firstGroup(match, 2, 12), match.group(14)));
    }
    final match = _dotted?.firstMatch(text) ?? _dayMonth.firstMatch(text);
    if (match == null) return (null, null);
    final day = int.parse(match.group(monthFirst ? 2 : 1)!);
    final month = int.parse(match.group(monthFirst ? 1 : 2)!);
    return (match, calendarDay(day, month, match.group(3)));
  }

  /// Nhóm thứ mấy khớp, đếm từ 1.
  static int _firstGroup(Match match, int from, int count) =>
      [for (var i = 0; i < count; i++) i].firstWhere((i) => match.group(from + i) != null) + 1;

  /// [number] đọc "1.250" và "12,5". Trả null khi câu không có đơn vị nào của thứ tiếng này.
  (String, double)? takeAmount(String text, double Function(String text, bool isScaled) number) {
    if (language.joined) return _takeJapaneseAmount(text);
    final match = _amount.allMatches(text).lastOrNull;
    if (match == null) return null;
    final unit = match.group(3) ?? '';
    final scale = unit.toLowerCase() == 'k'
        ? 1000
        : _scales.where((item) => item.$1.hasMatch(unit)).firstOrNull?.$2 ?? 1;
    final amount = number(match.group(1)!, scale > 1) * scale + int.parse(match.group(2) ?? '0') / 100;
    return (_without(text, match), (amount * 100).round() / 100);
  }

  (String, double)? _takeJapaneseAmount(String text) {
    final all = _japaneseAmount.allMatches(text).toList();
    final match =
        all.where((m) => m.group(1) != null || m.group(3) != null || m.group(6) != null).lastOrNull ??
            all.lastOrNull;
    if (match == null) return (text, 0);
    double number(String? part) => double.parse((part ?? '0').replaceAll(',', ''));
    final scale = switch (match.group(3)) { '万' => 10000, '千' => 1000, _ => 1 };
    // "1万5" là một vạn rưỡi.
    final restScale = match.group(5) != null ? 1000 : (match.group(4)?.length == 1 ? scale / 10 : 1);
    return (_without(text, match), number(match.group(2)) * scale + number(match.group(4)) * restScale);
  }
}
