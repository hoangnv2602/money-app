import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final String icon;
  final String color;
  final int type; // 1 = income, 2 = expense, 3 = debt/loan

  /// Tên nhóm để màn chọn danh mục gom thành từng thẻ; null với dữ liệu cache cũ.
  final String? groupName;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.type = 2, // default to expense
    this.groupName,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'category',
      color: json['color'] as String? ?? '#2563EB',
      // API trả 'transactionType'; giữ 'type' làm dự phòng cho dữ liệu cache cũ.
      type: (json['transactionType'] ?? json['type']) as int? ?? 2,
      groupName: json['categoryGroupName'] as String?,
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
  List<Object?> get props => [id, name, icon, color, type, groupName];
}