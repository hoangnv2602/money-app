import '../../../../core/network/api_service.dart';
import '../../domain/entities/category.dart';

/// Abstract interface for category remote data source
abstract class CategoryRemoteDataSource {
  Future<List<Category>> getCategories();
  Future<Category> createCategory(Category category);
  Future<void> deleteCategory(String id);
}

/// Implementation using ApiService
class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final ApiService _apiService;

  CategoryRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Category>> getCategories() async {
    final response = await _apiService.get('/categories');
    final list = response.data as List<dynamic>;
    return list
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Category> createCategory(Category category) async {
    final response = await _apiService.post(
      '/categories',
      data: category.toJson(),
    );
    return Category.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _apiService.delete('/categories/$id');
  }
}