/// So chữ tiếng Việt theo cả từ. Người dùng gõ có dấu thì so có dấu ("bán" khác "bạn"),
/// gõ không dấu thì bỏ dấu cả hai bên.
class VietnameseText {
  const VietnameseText._();

  static const _groups = {
    'a': 'àáảãạăằắẳẵặâầấẩẫậäå',
    'e': 'èéẻẽẹêềếểễệë',
    'i': 'ìíỉĩịîï',
    'o': 'òóỏõọôồốổỗộơờớởỡợö',
    'u': 'ùúủũụưừứửữựüû',
    'y': 'ỳýỷỹỵ',
    'd': 'đ',
    'c': 'ç',
    'n': 'ñ',
  };

  static final _plain = {
    for (final MapEntry(key: plain, value: accented) in _groups.entries)
      for (final char in accented.split('')) char: plain,
  };

  static String fold(String text) =>
      text.toLowerCase().split('').map((c) => _plain[c] ?? c).join();

  static bool containsPhrase(String text, String phrase, {bool ignoreAccents = false}) {
    final haystack = ignoreAccents ? fold(text) : text.toLowerCase();
    var needle = phrase.toLowerCase().trim();
    if (fold(haystack) == haystack) needle = fold(needle);
    if (needle.isEmpty) return false;

    // Tiếng Nhật viết liền, không có ranh giới từ.
    if (RegExp('[\u3040-\u30ff\u4e00-\u9fff]').hasMatch(needle)) return haystack.contains(needle);

    // Tiếng châu Âu thì nhận cả số nhiều: "2 cafés".
    return RegExp(
      '(?<![\\p{L}\\d])${RegExp.escape(needle)}${ignoreAccents ? '(?:e?s)?' : ''}(?![\\p{L}\\d])',
      unicode: true,
    ).hasMatch(haystack);
  }

  static Set<String> words(String text) => RegExp(r'[\p{L}\d]+', unicode: true)
      .allMatches(fold(text))
      .map((m) => m.group(0)!)
      .toSet();
}
