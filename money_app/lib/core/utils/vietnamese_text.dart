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

  static final _joinedScript = RegExp('[\u0e00-\u0e7f\u3040-\u30ff\u4e00-\u9fff\uac00-\ud7af]');

  static bool containsPhrase(String text, String phrase, {bool ignoreAccents = false}) {
    // Nhật, Trung, Hàn, Thái viết liền hoặc dính trợ từ, không có ranh giới từ.
    if (_joinedScript.hasMatch(phrase)) return text.toLowerCase().contains(phrase.toLowerCase().trim());

    final haystack = ignoreAccents ? fold(text) : text.toLowerCase();
    var needle = phrase.toLowerCase().trim();
    if (fold(haystack) == haystack) needle = fold(needle);
    if (needle.isEmpty) return false;

    // Tiếng châu Âu thì nhận cả số nhiều: "2 cafés".
    return RegExp(
      '(?<![\\p{L}\\d])${RegExp.escape(needle)}${ignoreAccents ? '(?:e?s)?' : ''}(?![\\p{L}\\d])',
      unicode: true,
    ).hasMatch(haystack);
  }

  static Set<String> words(String text) => RegExp(r'[\p{L}\p{M}\d]+', unicode: true)
      .allMatches(fold(text))
      .map((m) => m.group(0)!)
      .toSet();
}
