import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../entities/category.dart';

/// Cách xếp danh mục trong màn chọn.
enum CategorySort { name, frequency }

class CategorySortStore {
  final SharedPreferences _prefs;

  CategorySortStore(this._prefs);

  CategorySort read() => _prefs.getString(StorageKeys.categorySort) == CategorySort.frequency.name
      ? CategorySort.frequency
      : CategorySort.name;

  Future<void> write(CategorySort sort) => _prefs.setString(StorageKeys.categorySort, sort.name);
}

/// Số lần dùng của từng danh mục.
class CategoryUsage {
  final Map<String, int> _own;
  final Map<String, int> _family;

  const CategoryUsage._(this._own, this._family);

  factory CategoryUsage.of(Iterable<Transaction> history, Iterable<Category> categories) {
    final parents = {for (final c in categories) c.id: c.parentCategoryId};
    final own = <String, int>{}, family = <String, int>{};
    for (final id in history.map((t) => t.categoryId).nonNulls) {
      own[id] = (own[id] ?? 0) + 1;
      final top = parents[id] ?? id;
      family[top] = (family[top] ?? 0) + 1;
    }
    return CategoryUsage._(own, family);
  }

  /// Dùng nhiều đứng trước; bằng nhau thì giữ thứ tự sẵn có (theo tên).
  ///
  /// [byFamily] tính cả danh mục con, để "Ăn uống" không tụt xuống dưới chỉ vì người dùng toàn
  /// chọn "Cà phê" nằm trong nó.
  List<Category> sort(List<Category> categories, {required bool byFamily}) {
    int count(Category c) => (byFamily ? _family[c.id] : _own[c.id]) ?? 0;
    final indexed = categories.indexed.toList()
      ..sort((a, b) {
        final byCount = count(b.$2).compareTo(count(a.$2));
        return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
      });
    return [for (final (_, category) in indexed) category];
  }
}
