import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../../../core/sync/offline_writer.dart';
import '../../../../core/sync/record_cache.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/category_group.dart';
import '../../domain/requests/create_category_request.dart';
import '../../domain/requests/update_category_request.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_datasource.dart';
import '../datasources/category_remote_datasource.dart';

/// Đọc từ máy trước, gọi mạng sau.
class CategoryRepositoryImpl implements CategoryRepository {
  static const _groupCache = 'category_group';

  final CategoryRemoteDataSource _remoteDataSource;
  final CategoryLocalDataSource _localDataSource;
  final OfflineWriter _writer;
  final RecordCache _cache;
  final Future<void> Function() _syncNow;

  CategoryRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._writer,
    this._cache,
    this._syncNow,
  );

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

  /// Đã ghi xong trên server rồi, nên đọc lại hỏng (rớt mạng đúng lúc này) không được
  /// biến thành lỗi của thao tác ghi; lượt đồng bộ sau sẽ kéo về.
  ///
  /// Đọc lại cả danh sách thay vì lưu bản ghi vừa nhận: phản hồi lúc tạo không kèm tên
  /// nhóm, lưu thẳng thì danh mục mới nằm nhầm ở thẻ "Khác".
  Future<void> _refreshAfterWrite() async {
    try {
      await _refresh();
    } on AppException catch (e) {
      if (!e.isOffline) rethrow;
    }
  }

  @override
  Future<List<CategoryGroup>> getCategoryGroups() async {
    try {
      final groups = await _remoteDataSource.getCategoryGroups();
      await _cache.replaceAll(_groupCache, groups.map((g) => g.toJson()));
      return groups;
    } on AppException catch (e) {
      if (!e.isOffline || !await _cache.hasSnapshot(_groupCache)) rethrow;
      return (await _cache.read(_groupCache)).map(CategoryGroup.fromJson).toList();
    }
  }

  Future<Category?> _findLocal(String? id) async => id == null
      ? null
      : (await _localDataSource.getCategories()).where((c) => c.id == id).firstOrNull;

  @override
  Future<Category> createCategory(CreateCategoryRequest request) {
    final id = const Uuid().v4();
    final withId = request.withId(id);

    return _writer.write(
      entityType: 'category',
      entityId: id,
      action: SyncActionType.create,
      payload: withId.toJson(),
      online: () async {
        final created = await _remoteDataSource.createCategory(withId);
        await _refreshAfterWrite();
        return created;
      },
      offline: () async {
        final group = await _cache.find(_groupCache, request.categoryGroupId);
        final parent = await _findLocal(request.parentCategoryId);
        final category = Category(
          id: id,
          name: request.name,
          icon: request.icon,
          color: request.color,
          type: request.transactionType,
          groupName: group?['name'] as String?,
          parentCategoryId: parent?.id,
          parentCategoryName: parent?.name,
          isSystem: false,
        );
        await _localDataSource.saveUnsynced(category);
        return category;
      },
    );
  }

  @override
  Future<Category> updateCategory(String id, UpdateCategoryRequest request) => _writer.write(
        entityType: 'category',
        entityId: id,
        action: SyncActionType.update,
        payload: request.toJson(),
        online: () async {
          final updated = await _remoteDataSource.updateCategory(id, request);
          await _refreshAfterWrite();
          return updated;
        },
        offline: () async {
          final current =
              (await _localDataSource.getCategories()).firstWhere((c) => c.id == id);
          final edited = current.copyWith(
            name: request.name,
            icon: request.icon,
            color: request.color,
            isActive: request.isActive,
          );
          final updated = request.parentCategoryId == null
              ? edited
              : edited.withParent(await _findLocal(request.parentCategoryId));
          await _localDataSource.saveUnsynced(updated);
          return updated;
        },
      );

  @override
  Future<void> deleteCategory(String id) => _writer.write<void>(
        entityType: 'category',
        entityId: id,
        action: SyncActionType.delete,
        online: () async {
          await _remoteDataSource.deleteCategory(id);
          await _localDataSource.deleteCategory(id);
        },
        offline: () async {
          // Server cũng chặn, nhưng tới lúc đó người dùng đã rời màn này từ lâu.
          if (await _localDataSource.isInUse(id)) {
            throw const AppException(
              'Danh mục đang được dùng nên không xoá được. '
              'Bạn có thể ẩn danh mục này thay vì xoá.',
            );
          }
          await _localDataSource.markDeleted(id);
        },
      );

  @override
  Future<void> mergeCategory(String id, String targetId) async {
    // Giao dịch ghi lúc mất mạng còn trỏ tới danh mục sắp xoá: phải lên server trước.
    await _writer.flush();
    if (await _writer.hasPendingMention(id)) {
      throw const AppException(
        'Còn giao dịch của danh mục này chưa gửi lên được. Hãy kiểm tra mạng rồi thử lại.',
      );
    }

    await _remoteDataSource.mergeCategory(id, targetId);
    await _localDataSource.deleteCategory(id);
    try {
      await _syncNow();
    } catch (_) {
      // Đã gộp xong trên server, lượt đồng bộ sau sẽ kéo phần còn lại về.
    }
  }
}
