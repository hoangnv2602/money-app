import 'dart:async';

import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_datasource.dart';
import '../datasources/category_remote_datasource.dart';

/// Đọc từ máy trước, gọi mạng sau.
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource _remoteDataSource;
  final CategoryLocalDataSource _localDataSource;

  CategoryRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async {
    if (forceRefresh) await _refresh();

    final cached = await _localDataSource.getCategories();

    if (cached.isNotEmpty) {
      if (!forceRefresh) unawaited(_refreshQuietly());
      return cached;
    }

    // Trước đây chỗ này trả về một danh sách danh mục viết cứng bằng tiếng Anh với id
    // '1'-'8'. Những id đó không tồn tại trên server, nên người dùng chọn xong là mọi
    // lời gọi tạo giao dịch trả về 400 — mà lỗi gốc (mất mạng) thì bị giấu mất.
    await _refresh();
    return _localDataSource.getCategories();
  }

  Future<void> _refresh() async {
    final categories = await _remoteDataSource.getCategories();
    await _localDataSource.saveCategories(categories);
  }

  Future<void> _refreshQuietly() async {
    try {
      await _refresh();
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
    }
  }

  @override
  Future<Category> createCategory(Category category) async {
    final created = await _remoteDataSource.createCategory(category);
    await _localDataSource.saveCategories([created]);
    return created;
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _remoteDataSource.deleteCategory(id);
  }
}
