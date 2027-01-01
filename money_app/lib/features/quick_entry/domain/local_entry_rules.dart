import 'quick_entry_language.dart';
import 'quick_entry_languages.dart';

/// Biểu thức dựng từ [QuickEntryLanguage]. Bản sao của `compile` trong `quickEntry.ts` bên web.
class LocalEntryRules {
  final QuickEntryLanguage language;
  final List<(RegExp, int)> _days;
  final RegExp _weekday;
  final RegExp? _monthName;
  final RegExp? _monthDay;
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
    this._monthDay,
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
      _cache.putIfAbsent(code, () {
        final language = languageOf(code);
        return language == null ? null : _build(language);
      });

  /// "zh_Hant", "pt_BR" dùng chung từ vựng với "zh", "pt".
  static QuickEntryLanguage? languageOf(String code) =>
      quickEntryLanguages[code.split(RegExp('[-_]')).first];

  static const _start = r'(?<![\p{L}\d.,/])';
  static const _never = '(?!)';
  static RegExp _regex(String pattern) => RegExp(pattern, unicode: true, caseSensitive: false);

  /// "3月14日", "3월 14일", "2025/3/14".
  static final _eastAsianDate = _regex(
    r'(?<![\d/])(?:(\d{4})\s*[年년/]\s*)?(\d{1,2})\s*(?:[月월]\s*(\d{1,2})\s*[日일号號]|/\s*(\d{1,2}))(?![\d/])[のに에]?',
  );

  /// "8万5千円", "1万2000円", "1만 2천원", "1.5万", "¥850", "NT\$120".
  /// Nhóm: ký hiệu đứng trước, số, hàng, phần còn lại, hàng của phần còn lại, đơn vị đứng sau.
  static RegExp _joinedAmount(QuickEntryLanguage data) {
    final scales = data.scales.keys.join('|');
    const before = '(?<!\\p{L})(?:[a-z]{0,2}\\\$|$quickEntrySymbolsBefore)|[\$€£¥₩฿]';
    final rest = '(?:\\s+(?=\\d[\\d,]*\\s*(?:$scales|${data.money})))?(\\d[\\d,]*)\\s*($scales)?';
    return _regex(
      '($before)?\\s*(\\d[\\d,]*(?:\\.\\d+)?)(?:\\s*($scales|k(?![a-z]))(?:$rest)?)?'
      '\\s*(${data.money}|(?:$quickEntrySymbolsAfter)(?!\\p{L}))?',
    );
  }

  static LocalEntryRules _build(QuickEntryLanguage data) {
    final start = data.joined ? '' : _start;
    final end = data.joined ? '' : r'(?![\p{L}\d])';
    final dayEnd = data.joined ? data.dayTail : end;
    final gap = data.joined ? r'\s*' : r'\s+';
    final before = data.before.isEmpty ? '' : '(?:(?:${data.before})$gap)?';
    final letter = data.joined ? '' : r'\p{L}';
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
              '$start$before(?<!\\d)(\\d{1,2})(?:er|\\.|º)?$gap(?:de\\s+)?(?:${anyOf(data.months)})'
              '(?:$gap(?:de\\s+)?(2[05]\\d{2}))?$end',
            ),
      data.monthFirst
          ? _regex('$start(?:${anyOf(data.months)})\\s+(\\d{1,2})(?:\\.|-?\\p{L}{2,3}(?!\\p{L}))?$end')
          : null,
      _regex('(?<![$letter\\d/.,])$before(\\d{1,2})/(\\d{1,2})(?:/(\\d{4}))?(?![$letter\\d/])'),
      data.dotted ? _regex('$_start$before(\\d{1,2})\\.(\\d{1,2})\\.(\\d{4})?(?!\\d)') : null,
      data.joined ? _joinedAmount(data) : _regex(
        '$_start(?:(?:[a-z]{0,2}[\$€£]|$quickEntrySymbolsBefore)\\s*)?($number)\\s*(?:€(\\d{2})'
        '|(${[...data.scales.keys, 'k'].join('|')})(?:\\s*(?:de\\s+)?(?:${data.money}))?'
        '|(?:${data.money}))$end',
      ),
      _regex('$_start(?:s/\\.?\\s*)?($number)(?![\\p{L}\\d/])'),
      _regex(data.joined ? '(?:${data.dangling})\$' : '\\s+(?:${data.dangling})\$'),
      [for (final (pattern, name) in data.debts) (_regex(pattern), name)],
      [for (final MapEntry(:key, :value) in data.scales.entries) (_regex('^(?:$key)\$'), value)],
    );
  }

  /// Chữ số và ký hiệu của bàn phím châu Á, Ả Rập: "８５０", "๘๕๐", "٨٥٠" thành "850".
  String prepare(String text) => String.fromCharCodes([
          for (final code in text.runes)
            if (!_isMark(code))
              if (code >= 0xff01 && code <= 0xff5e)
              code - 0xfee0
            else if (code == 0xffe5)
              0xa5
            else if (code == 0x3000)
              0x20
            else if (code == 0x3001)
              0x2c
            else if (code == 0x3002)
              0x2e
            else if (code >= 0xe50 && code <= 0xe59)
              code - 0xe50 + 0x30
            else if ((code >= 0x660 && code <= 0x669) || (code >= 0x6f0 && code <= 0x6f9))
              code % 16 + 0x30
            else if (code == 0x66b)
              0x2e
            else if (code == 0x66c || code == 0x60c)
              0x2c
            else
              code,
        ]).replaceAllMapped(_gluedPreposition, (m) => '${m[1]} ');

  /// Ký tự ẩn chỉ hướng viết, bàn phím Ả Rập và Do Thái hay chèn vào.
  static bool _isMark(int code) =>
      code == 0x200e || code == 0x200f || (code >= 0x2066 && code <= 0x2069);

  /// "ב50", "ب300": giới từ viết dính vào số.
  static final _gluedPreposition = _regex(r'(?<!\p{L})([בب])-?(?=\d)');

  String nameOf(String name) =>
      language.nameFix.fold(name, (text, fix) => text.replaceFirst(_regex(fix[0]), fix[1]));

  String without(String text, Match match) =>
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
      if (pattern.firstMatch(text) case final match?) return (without(text, match), daysAgo(days));
    }

    if (_weekday.firstMatch(text) case final match?) {
      final weekday = _firstGroup(match, 2, 7);
      final days = (now.weekday - weekday) % 7;
      final isLast = match.group(1) != null || match.group(9) != null;
      if (language.lastWeek.isNotEmpty &&
          _regex('^(?:${language.lastWeek})').hasMatch(match.group(1) ?? '')) {
        return (without(text, match), daysAgo(now.weekday - weekday + 7));
      }
      return (without(text, match), daysAgo(days == 0 && isLast ? 7 : days));
    }

    final (match, date) = _calendar(text, monthFirst, calendarDay);
    return match == null || date == null ? null : (without(text, match), date);
  }

  (Match?, DateTime?) _calendar(
    String text,
    bool monthFirst,
    DateTime? Function(int day, int month, String? year) calendarDay,
  ) {
    if (_monthName == null) {
      final match = _eastAsianDate.firstMatch(text);
      if (match == null) return (null, null);
      return (match, calendarDay(int.parse(match.group(3) ?? match.group(4)!), int.parse(match.group(2)!), match.group(1)));
    }
    if (_monthDay?.firstMatch(text) case final match?) {
      final date = calendarDay(int.parse(match.group(13)!), _firstGroup(match, 1, 12), null);
      if (date != null) return (match, date);
    }
    if (_monthName.firstMatch(text) case final match?) {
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
  (Match, double)? takeAmount(String text, double Function(String text, bool isScaled) number) {
    if (language.joined) return _takeJoinedAmount(text);
    final match = _amount.allMatches(text).lastOrNull;
    if (match == null) return null;
    final scale = _scaleOf(match.group(3));
    final amount = number(match.group(1)!, scale > 1) * scale + int.parse(match.group(2) ?? '0') / 100;
    return (match, amount);
  }

  num _scaleOf(String? unit) => switch (unit) {
        null => 1,
        'k' || 'K' => 1000,
        _ => _scales.where((item) => item.$1.hasMatch(unit)).firstOrNull?.$2 ?? 1,
      };

  (Match, double)? _takeJoinedAmount(String text) {
    final all = _amount.allMatches(text).toList();
    final match =
        all.where((m) => m.group(1) != null || m.group(3) != null || m.group(6) != null).lastOrNull ??
            all.lastOrNull;
    if (match == null) return null;
    double number(String? part) => double.parse((part ?? '0').replaceAll(',', ''));
    final scale = _scaleOf(match.group(3));
    // "1万5" là một vạn rưỡi.
    final restScale = match.group(5) != null ? _scaleOf(match.group(5)) : (match.group(4)?.length == 1 ? scale / 10 : 1);
    return (match, number(match.group(2)) * scale + number(match.group(4)) * restScale);
  }
}
