import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/category_look.dart';
import '../../../../core/utils/vietnamese_text.dart';
import '../../domain/entities/category.dart';

abstract class CategoryLocalDataSource {
  Future<List<Category>> getCategories();
  Future<void> saveCategories(List<Category> categories);
  Future<void> deleteCategory(String id);

  /// Lưu một thay đổi chưa gửi được lên server.
  Future<void> saveUnsynced(Category category);

  /// Ẩn đi nhưng giữ dòng cho tới khi server xoá xong: xoá hẳn thì lượt làm mới kế tiếp
  /// lại kéo nó về.
  Future<void> markDeleted(String id);

  /// Còn giao dịch hoặc danh mục con trỏ tới.
  Future<bool> isInUse(String id);
}

class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  final AppDatabase _database;

  CategoryLocalDataSourceImpl(this._database);

  @override
  Future<List<Category>> getCategories() async {
    final rows =
        await (_database.select(_database.categoriesTable)
              ..where((tbl) => tbl.isDeleted.equals(false)))
            .get();

    // SQLite so theo mã ký tự nên "Ăn uống", "Đầu tư" rơi xuống dưới chữ Z.
    final sortKeys = {for (final row in rows) row: VietnameseText.fold(row.name)};
    rows.sort((a, b) => sortKeys[a]!.compareTo(sortKeys[b]!));

    return rows
        .map(
          (row) => Category(
            id: row.categoryId,
            name: row.name,
            icon: CategoryLook.of(row.name, row.icon, row.color).$1,
            color: CategoryLook.of(row.name, row.icon, row.color).$2,
            type: row.type,
            // Trước đây quên đọc lại hai trường này, nên danh mục cache lúc nào cũng
            // rơi vào thẻ "Khác" và không bao giờ thấy được cây cha/con.
            groupName: row.groupName,
            parentCategoryId: row.parentCategoryId,
            parentCategoryName: row.parentCategoryName,
            isSystem: row.isSystem,
            isActive: row.isActive,
            ownerId: row.ownerId,
          ),
        )
        .toList();
  }

  @override
  Future<void> deleteCategory(String id) =>
      (_database.delete(_database.categoriesTable)
            ..where((tbl) => tbl.categoryId.equals(id)))
          .go();

  @override
  Future<void> markDeleted(String id) => (_database.update(_database.categoriesTable)
        ..where((tbl) => tbl.categoryId.equals(id)))
      .write(const CategoriesTableCompanion(isDeleted: Value(true), isSynced: Value(false)));

  @override
  Future<bool> isInUse(String id) async {
    final transaction = await (_database.select(_database.transactionsTable)
          ..where((tbl) => tbl.categoryId.equals(id) & tbl.isDeleted.equals(false))
          ..limit(1))
        .get();
    if (transaction.isNotEmpty) return true;

    final child = await (_database.select(_database.categoriesTable)
          ..where((tbl) => tbl.parentCategoryId.equals(id) & tbl.isDeleted.equals(false))
          ..limit(1))
        .get();
    return child.isNotEmpty;
  }

  @override
  Future<void> saveUnsynced(Category category) => _save([category], isSynced: false);

  @override
  Future<void> saveCategories(List<Category> categories) async {
    final waiting = await (_database.select(_database.categoriesTable)
          ..where((tbl) => tbl.isSynced.equals(false)))
        .get();
    final waitingIds = {for (final row in waiting) row.categoryId};

    await _save(categories.where((c) => !waitingIds.contains(c.id)), isSynced: true);
  }

  Future<void> _save(Iterable<Category> categories, {required bool isSynced}) async {
    await _database.batch((batch) {
      for (final category in categories) {
        final companion = CategoriesTableCompanion.insert(
          categoryId: category.id,
          name: category.name,
          icon: Value(category.icon),
          color: Value(category.color),
          type: category.type,
          groupName: Value(category.groupName),
          parentCategoryId: Value(category.parentCategoryId),
          parentCategoryName: Value(category.parentCategoryName),
          isSystem: Value(category.isSystem),
          isActive: Value(category.isActive),
          isSynced: Value(isSynced),
        );

        batch.insert(
          _database.categoriesTable,
          companion,
          onConflict: DoUpdate(
            (_) => companion,
            target: [_database.categoriesTable.categoryId],
          ),
        );
      }
    });
  }
}
