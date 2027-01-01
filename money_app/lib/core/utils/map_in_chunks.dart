/// Như `rows.map(convert).toList()` nhưng nhường luồng giao diện sau mỗi nhóm.
///
/// Dựng vài nghìn đối tượng một hơi là màn hình đứng cả giây trên máy yếu. Danh sách ngắn thì
/// không nhường, để màn nhỏ hiện ngay trong cùng một nhịp.
Future<List<R>> mapInChunks<T, R>(List<T> rows, R Function(T row) convert) async {
  const chunk = 200;

  final result = <R>[];
  for (var i = 0; i < rows.length; i++) {
    if (i > 0 && i % chunk == 0) await Future<void>.delayed(Duration.zero);
    result.add(convert(rows[i]));
  }
  return result;
}
