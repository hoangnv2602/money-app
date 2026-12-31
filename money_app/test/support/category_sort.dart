import 'package:money_app/core/di/injection.dart';
import 'package:money_app/features/category/domain/services/category_sort.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Màn chọn danh mục đọc cách xếp đã lưu, nên test nào mở nó cũng phải có chỗ lưu này.
Future<void> registerCategorySort() async {
  SharedPreferences.setMockInitialValues({});
  sl.registerSingleton<CategorySortStore>(
      CategorySortStore(await SharedPreferences.getInstance()));
}
