import 'dart:async';

import '../../domain/entities/category.dart';
import '../../domain/entities/category_group.dart';
import '../../domain/requests/create_category_request.dart';
import '../../domain/requests/update_category_request.dart';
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
      // Không gọi mạng ở đây. Trước đây mỗi lượt đọc bắn thêm một lượt làm mới nền,
      // mà lượt làm mới ghi xuống SQLite lại bắn sự kiện đổi dữ liệu -> màn hình đọc
      // lại -> làm mới lần nữa: vòng lặp vô tận. Việc kéo dữ liệu về nay là của
      // SyncEngine, đọc chỉ là đọc.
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

  @override
  Future<List<CategoryGroup>> getCategoryGroups() => _remoteDataSource.getCategoryGroups();

  // Danh mục ghi thẳng lên server chứ không qua hàng đợi ngoại tuyến như giao dịch: giao
  // dịch tạo sau đó trỏ tới id của nó, mà id này do server cấp.
  //
  // Ghi xong đọc lại cả danh sách thay vì lưu bản ghi vừa nhận: phản hồi lúc tạo không
  // kèm tên nhóm, lưu thẳng thì danh mục mới nằm nhầm ở thẻ "Khác".
  @override
  Future<Category> createCategory(CreateCategoryRequest request) async {
    final created = await _remoteDataSource.createCategory(request);
    await _refresh();
    return created;
  }

  @override
  Future<Category> updateCategory(String id, UpdateCategoryRequest request) async {
    final updated = await _remoteDataSource.updateCategory(id, request);
    await _refresh();
    return updated;
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _remoteDataSource.deleteCategory(id);
    await _localDataSource.deleteCategory(id);
  }
}
