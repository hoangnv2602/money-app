import '../../../core/utils/vietnamese_text.dart';
import '../../category/domain/entities/category.dart';
import '../../../core/locale/app_text.dart';

/// Các dòng cùng một tên danh mục lạ và cùng chiều tiền, xếp chung một chỗ.
class ImportCategoryGroup {
  /// Rỗng khi các dòng đó không ghi danh mục.
  final String name;
  final bool isOutgoing;
  final int count;

  /// Null = tạo danh mục mới tên [newName].
  final Category? category;

  const ImportCategoryGroup({
    required this.name,
    required this.isOutgoing,
    required this.count,
    required this.category,
  });

  String get newName => name.isEmpty ? appText.uncategorized : name;

  static String keyOf(String name, bool isOutgoing) => 
      '${isOutgoing ? '-' : '+'}${VietnameseText.fold(name.trim())}';

  String get key => keyOf(name, isOutgoing);
}
