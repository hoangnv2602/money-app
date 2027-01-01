import '../utils/vietnamese_text.dart';
import 'debt_balance.dart';

/// Những tiếng viết bằng chữ Latin mà tên người đổi đuôi theo câu. Chữ Nga, Hy Lạp thì nhận ra ngay từ mặt chữ.
const _inflected = {'pl', 'cs', 'sk', 'sr', 'hu', 'tr'};
final _otherScripts = RegExp('[\u0370-\u03ff\u0400-\u04ff]');
final _vowels = RegExp('[aeiouyаеиоуыэюяьъієαεηιουω]');
final _ending = RegExp(r'^(?:ovi|owi|em|om|ie|ye|ya|den|dan|nak|nek|tol|ом|ем|им|ой|еи|ови|еви)$');
final _longEnding = RegExp(r'(?:owi|ovi|ови|еви)$');
final _stemEnding = RegExp(r'(?<=.{3})(?:owi|ovi|ови|еви)$');
final _sigma = RegExp(r'[ςσ]$');

/// Người đã có trong sổ nợ mà tên vừa gõ có lẽ đang nói tới. Sổ nợ gộp theo tên, lệch một chữ là tách thành hai người.
/// Chỉ để gợi ý: "Hoa" và "Hoà" vẫn có thể là hai người. Bản sao của `similarPerson.ts` bên web.
String? similarPerson(String typed, Iterable<String> names, {required String language}) {
  final key = DebtBalance.keyOf(typed);
  if (key.isEmpty || names.any((name) => DebtBalance.keyOf(name) == key)) return null;
  final plain = VietnameseText.fold(key);
  final inflected = _inflected.contains(language) || _otherScripts.hasMatch(key);

  String? best;
  int? bestGap;
  for (final name in names) {
    final other = DebtBalance.keyOf(name);
    final otherPlain = VietnameseText.fold(other);
    int? gap;
    // Một bên gõ không dấu. Cả hai đều có dấu mà khác nhau ("Hưng", "Hùng") thì là hai tên.
    if (plain == otherPlain && (plain == key || otherPlain == other)) {
      gap = 0;
    } else if (inflected) {
      gap = _wordsGap(plain.split(' '), otherPlain.split(' '));
    }
    if (gap != null && (bestGap == null || gap < bestGap)) {
      best = name;
      bestGap = gap;
    }
  }
  return best;
}

int? _wordsGap(List<String> words, List<String> others) {
  if (words.length != others.length) return null;
  var total = 0;
  for (var i = 0; i < words.length; i++) {
    final gap = _endingGap(words[i], others[i]);
    if (gap == null) return null;
    total += gap;
  }
  return total;
}

/// Số chữ khác nhau ở đuôi, null là hai từ không liên quan: "Анне" và "Анна" khác 1 chữ mỗi bên.
int? _endingGap(String a, String b) {
  final left = a.replaceFirst(_sigma, '');
  final right = b.replaceFirst(_sigma, '');
  var same = 0;
  while (same < left.length && same < right.length && left[same] == right[same]) {
    same++;
  }
  final (tailA, tailB) = (left.substring(same), right.substring(same));
  final gap = tailA.length + tailB.length;
  if (gap == 0) return 0;
  if (same < 2) return null;
  if ((tailA.isEmpty && _ending.hasMatch(tailB)) || (tailB.isEmpty && _ending.hasMatch(tailA))) return gap;

  // "Павел" – "Павлу", "Marek" – "Markowi": nguyên âm giữa từ rụng đi khi đổi đuôi.
  String bones(String word) => word.replaceFirst(_stemEnding, '').replaceAll(_vowels, '');
  final isShort =
      (tailA.length <= 2 && tailB.length <= 2) || _longEnding.hasMatch(left) || _longEnding.hasMatch(right);
  return isShort && bones(left) == bones(right) ? gap : null;
}
