import '../entities/category.dart';
import '../entities/category_group.dart';
import '../requests/create_category_request.dart';
import '../requests/update_category_request.dart';

abstract class CategoryRepository {
  /// [forceRefresh] để chờ mạng thay vì trả ngay dữ liệu trong máy.
  Future<List<Category>> getCategories({bool forceRefresh = false});
  Future<List<CategoryGroup>> getCategoryGroups();
  Future<Category> createCategory(CreateCategoryRequest request);
  Future<Category> updateCategory(String id, UpdateCategoryRequest request);
  Future<void> deleteCategory(String id);

  /// Chuyển mọi thứ của [id] sang [targetId] rồi xoá [id]. Không hoàn tác được và chỉ làm được
  /// khi có mạng: giao dịch ở máy khác cũng phải chuyển theo trong cùng một lượt.
  Future<void> mergeCategory(String id, String targetId);
}
