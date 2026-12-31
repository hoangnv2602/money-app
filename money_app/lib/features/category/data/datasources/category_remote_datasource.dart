import '../../../../core/network/api_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/category_group.dart';
import '../../domain/requests/create_category_request.dart';
import '../../domain/requests/update_category_request.dart';

/// Abstract interface for category remote data source
abstract class CategoryRemoteDataSource {
  Future<List<Category>> getCategories();
  Future<List<CategoryGroup>> getCategoryGroups();
  Future<Category> createCategory(CreateCategoryRequest request);
  Future<Category> updateCategory(String id, UpdateCategoryRequest request);
  Future<void> deleteCategory(String id);
  Future<void> mergeCategory(String id, String targetId);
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
  Future<List<CategoryGroup>> getCategoryGroups() async {
    final response = await _apiService.get('/categories/groups');
    return (response.data as List<dynamic>)
        .map((json) => CategoryGroup.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Category> createCategory(CreateCategoryRequest request) async {
    final response = await _apiService.post('/categories', data: request.toJson());
    return Category.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Category> updateCategory(String id, UpdateCategoryRequest request) async {
    final response = await _apiService.put('/categories/$id', data: request.toJson());
    return Category.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _apiService.delete('/categories/$id');
  }

  @override
  Future<void> mergeCategory(String id, String targetId) async {
    await _apiService.post('/categories/$id/merge', data: {'targetCategoryId': targetId});
  }
}