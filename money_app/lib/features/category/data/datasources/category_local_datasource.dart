import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/category.dart';

abstract class CategoryLocalDataSource {
  Future<List<Category>> getCategories();
  Future<void> saveCategories(List<Category> categories);
  Future<void> deleteCategory(String id);
}

class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  final AppDatabase _database;

  CategoryLocalDataSourceImpl(this._database);

  @override
  Future<List<Category>> getCategories() async {
    final rows =
        await (_database.select(_database.categoriesTable)
              ..where((tbl) => tbl.isDeleted.equals(false))
              ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
            .get();

    return rows
        .map(
          (row) => Category(
            id: row.categoryId,
            name: row.name,
            icon: row.icon ?? 'category',
            color: row.color ?? '#94A3B8',
            type: row.type,
            // Trước đây quên đọc lại hai trường này, nên danh mục cache lúc nào cũng
            // rơi vào thẻ "Khác" và không bao giờ thấy được cây cha/con.
            groupName: row.groupName,
            parentCategoryId: row.parentCategoryId,
            parentCategoryName: row.parentCategoryName,
            isSystem: row.isSystem,
            isActive: row.isActive,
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
  Future<void> saveCategories(List<Category> categories) async {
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
