/// So chữ tiếng Việt theo cả từ. Người dùng gõ có dấu thì so có dấu ("bán" khác "bạn"),
/// gõ không dấu thì bỏ dấu cả hai bên.
class VietnameseText {
  const VietnameseText._();

  static const _groups = {
    'a': 'àáâãäåāăąǎǟǡǻȁȃȧḁạảấầẩẫậắằẳẵặ',
    'b': 'ḃḅḇ',
    'c': 'çćĉċčḉ',
    'd': 'ďḋḍḏḑḓđ',
    'e': 'èéêëēĕėęěȅȇȩḕḗḙḛḝẹẻẽếềểễệ',
    'f': 'ḟ',
    'g': 'ĝğġģǧǵḡ',
    'h': 'ĥȟḣḥḧḩḫẖ',
    'i': 'ìíîïĩīĭįǐȉȋḭḯỉịı',
    'j': 'ĵǰ',
    'k': 'ķǩḱḳḵ',
    'l': 'ĺļľḷḹḻḽł',
    'm': 'ḿṁṃ',
    'n': 'ñńņňǹṅṇṉṋ',
    'o': 'òóôõöōŏőơǒǫǭȍȏȫȭȯȱṍṏṑṓọỏốồổỗộớờởỡợø',
    'p': 'ṕṗ',
    'r': 'ŕŗřȑȓṙṛṝṟ',
    's': 'śŝşšșṡṣṥṧṩ',
    't': 'ţťțṫṭṯṱẗ',
    'u': 'ùúûüũūŭůűųưǔǖǘǚǜȕȗṳṵṷṹṻụủứừửữự',
    'v': 'ṽṿ',
    'w': 'ŵẁẃẅẇẉẘ',
    'x': 'ẋẍ',
    'y': 'ýÿŷȳẏẙỳỵỷỹ',
    'z': 'źżžẑẓẕ',
    'æ': 'ǣǽ',
    'ø': 'ǿ',
    'ſ': 'ẛ',
    'ʒ': 'ǯ',
    'ʹ': 'ʹ',
    'α': 'ά',
    'ε': 'έ',
    'η': 'ή',
    'ι': 'ΐίϊ',
    'ο': 'ό',
    'υ': 'ΰϋύ',
    'ω': 'ώ',
    'ϒ': 'ϓϔ',
    'г': 'ѓ',
    'е': 'ѐё',
    'и': 'йѝ',
    'к': 'ќ',
    'у': 'ў',
    'і': 'ї',
    'ا': 'آأإ',
    'ه': 'ة',
    'و': 'ؤ',
    'ي': 'ئى',
  };

  static final _plain = {
    for (final MapEntry(key: plain, value: accented) in _groups.entries)
      for (final char in accented.split('')) char: plain,
  };

  static String fold(String text) =>
      text.toLowerCase().replaceAll(_marks, '').split('').map((c) => _plain[c] ?? c).join();

  /// Dấu đứng riêng một ký tự: "İ" của tiếng Thổ viết thường ra hai ký tự, tiếng Ả Rập có dấu nguyên âm.
  static final _marks = RegExp('[\u0300-\u036f\u064b-\u065f\u0670]');

  /// Mạo từ, giới từ viết dính đầu từ: "הקפה", "بالكهرباء".
  static String _prefixOf(String needle) => RegExp('[\u0590-\u05ff]').hasMatch(needle)
      ? '[הבלומשכ]{0,2}'
      : RegExp('[\u0600-\u06ff]').hasMatch(needle)
          ? '(?:[وفبكل]?ال|لل|[وبل])?'
          : '';

  static final _joinedScript = RegExp('[\u0e00-\u0e7f\u3040-\u30ff\u4e00-\u9fff\uac00-\ud7af]');

  static final _foldedPhrases = <String, String>{};

  /// Một tên được so liền với hàng trăm từ khoá, nên nhớ kết quả của tên gần nhất.
  static (String text, bool isPlain) _lastPlain = ('', true);

  static bool _isPlain(String text) {
    if (_lastPlain.$1 != text) _lastPlain = (text, fold(text) == text);
    return _lastPlain.$2;
  }

  /// Từ khoá kết thúc bằng `*` là gốc từ: "продукт*" khớp "продукты".
  static bool containsPhrase(String text, String phrase, {bool ignoreAccents = false}) {
    // Nhật, Trung, Hàn, Thái viết liền hoặc dính trợ từ, không có ranh giới từ.
    if (_joinedScript.hasMatch(phrase)) return text.toLowerCase().contains(phrase.toLowerCase().trim());

    final haystack = ignoreAccents ? fold(text) : text.toLowerCase();
    var needle = phrase.toLowerCase().trim();
    if (_isPlain(haystack)) needle = _foldedPhrases[needle] ??= fold(needle);
    if (needle.isEmpty) return false;

    final isStem = ignoreAccents && needle.endsWith('*');
    if (isStem) needle = needle.substring(0, needle.length - 1);
    // Dựng RegExp tốn hơn nhiều lần so với tìm chuỗi. Đoán icon cho một danh mục phải thử hàng trăm từ khoá,
    // mà gần như từ nào cũng không có mặt.
    if (!haystack.contains(needle)) return false;
    // Tiếng châu Âu thì nhận cả số nhiều: "2 cafés".
    return RegExp(
      '(?<![\\p{L}\\d])${ignoreAccents ? _prefixOf(needle) : ''}${RegExp.escape(needle)}'
      '${isStem ? r'\p{L}*' : ignoreAccents ? '(?:e?s)?' : ''}(?![\\p{L}\\d])',
      unicode: true,
    ).hasMatch(haystack);
  }

  static Set<String> words(String text) => RegExp(r'[\p{L}\p{M}\d]+', unicode: true)
      .allMatches(fold(text))
      .map((m) => m.group(0)!)
      .toSet();
}
