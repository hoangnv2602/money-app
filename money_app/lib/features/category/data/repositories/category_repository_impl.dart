import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';

/// Category repository implementation
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource _remoteDataSource;

  CategoryRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Category>> getCategories() async {
    try {
      return await _remoteDataSource.getCategories();
    } catch (e) {
      // Return default categories on error
      return _defaultCategories;
    }
  }

  @override
  Future<Category> createCategory(Category category) async {
    return await _remoteDataSource.createCategory(category);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _remoteDataSource.deleteCategory(id);
  }

  List<Category> get _defaultCategories => [
    const Category(id: '1', name: 'Food & Dining', icon: 'restaurant', color: '#FF6B6B', type: 2),
    const Category(id: '2', name: 'Transportation', icon: 'directions_car', color: '#4ECDC4', type: 2),
    const Category(id: '3', name: 'Shopping', icon: 'shopping_bag', color: '#45B7D1', type: 2),
    const Category(id: '4', name: 'Bills & Utilities', icon: 'receipt', color: '#96CEB4', type: 2),
    const Category(id: '5', name: 'Entertainment', icon: 'movie', color: '#DDA0DD', type: 2),
    const Category(id: '6', name: 'Health', icon: 'local_hospital', color: '#98D8C8', type: 2),
    const Category(id: '7', name: 'Salary', icon: 'work', color: '#22C55E', type: 1),
    const Category(id: '8', name: 'Other', icon: 'more_horiz', color: '#94A3B8', type: 1),
  ];
}