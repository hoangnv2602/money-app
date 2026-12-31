/// So chữ tiếng Việt theo cả từ. Người dùng gõ có dấu thì so có dấu ("bán" khác "bạn"),
/// gõ không dấu thì bỏ dấu cả hai bên.
class VietnameseText {
  const VietnameseText._();

  static const _groups = {
    'a': 'àáảãạăằắẳẵặâầấẩẫậ',
    'e': 'èéẻẽẹêềếểễệ',
    'i': 'ìíỉĩị',
    'o': 'òóỏõọôồốổỗộơờớởỡợ',
    'u': 'ùúủũụưừứửữự',
    'y': 'ỳýỷỹỵ',
    'd': 'đ',
  };

  static final _plain = {
    for (final MapEntry(key: plain, value: accented) in _groups.entries)
      for (final char in accented.split('')) char: plain,
  };

  static String fold(String text) =>
      text.toLowerCase().split('').map((c) => _plain[c] ?? c).join();

  static bool containsPhrase(String text, String phrase) {
    var haystack = text.toLowerCase();
    var needle = phrase.toLowerCase().trim();
    if (fold(haystack) == haystack) needle = fold(needle);
    if (needle.isEmpty) return false;

    return RegExp(
      '(?<![\\p{L}\\d])${RegExp.escape(needle)}(?![\\p{L}\\d])',
      unicode: true,
    ).hasMatch(haystack);
  }

  static Set<String> words(String text) => RegExp(r'[\p{L}\d]+', unicode: true)
      .allMatches(fold(text))
      .map((m) => m.group(0)!)
      .toSet();
}
