import '../entities/category.dart';

abstract class CategoryRepository {
  /// [forceRefresh] để chờ mạng thay vì trả ngay dữ liệu trong máy.
  Future<List<Category>> getCategories({bool forceRefresh = false});
  Future<Category> createCategory(Category category);
  Future<void> deleteCategory(String id);
}
