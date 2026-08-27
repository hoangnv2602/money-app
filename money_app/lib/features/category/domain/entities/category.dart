import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final String icon;
  final String color;
  final int type; // 1 = income, 2 = expense, 3 = debt/loan in, 6 = debt/loan out

  /// Tên nhóm để màn chọn danh mục gom thành từng thẻ; null với dữ liệu cache cũ.
  final String? groupName;

  /// Id danh mục cha nếu đây là danh mục con; null nghĩa là cấp cao nhất. Tối đa 2 cấp.
  final String? parentCategoryId;

  /// Tên danh mục cha, kèm sẵn để hiển thị mà không phải tra thêm.
  final String? parentCategoryName;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.type = 2, // default to expense
    this.groupName,
    this.parentCategoryId,
    this.parentCategoryName,
  });

  /// Danh mục cấp cao nhất, có thể có danh mục con — khác với "không có cha" đơn
  /// thuần vì còn cần phân biệt với danh mục con khi vẽ cây 2 cấp.
  bool get isParent => parentCategoryId == null;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'category',
      color: json['color'] as String? ?? '#2563EB',
      // API trả 'transactionType'; giữ 'type' làm dự phòng cho dữ liệu cache cũ.
      type: (json['transactionType'] ?? json['type']) as int? ?? 2,
      groupName: json['categoryGroupName'] as String?,
      parentCategoryId: json['parentCategoryId'] as String?,
      parentCategoryName: json['parentCategoryName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'type': type,
    };
  }

  @override
  List<Object?> get props =>
      [id, name, icon, color, type, groupName, parentCategoryId, parentCategoryName];
}