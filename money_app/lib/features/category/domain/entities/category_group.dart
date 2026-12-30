import 'package:equatable/equatable.dart';

/// Nhóm danh mục, do quản trị đặt sẵn. App chỉ cần để biết danh mục mới thuộc nhóm nào.
class CategoryGroup extends Equatable {
  final String id;
  final String name;

  /// Các loại giao dịch đang có trong nhóm. Nhóm không mang loại, nên đây là cách duy
  /// nhất biết "Lương & thưởng" không phải chỗ cho một danh mục chi tiêu.
  final Set<int> types;

  const CategoryGroup({required this.id, required this.name, required this.types});

  factory CategoryGroup.fromJson(Map<String, dynamic> json) => CategoryGroup(
        id: json['id'] as String,
        name: json['name'] as String,
        types: {
          for (final c in (json['categories'] as List<dynamic>?) ?? const [])
            (c as Map<String, dynamic>)['transactionType'] as int,
        },
      );

  /// Đúng hình dạng [CategoryGroup.fromJson] đọc vào.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categories': [
          for (final type in types) {'transactionType': type},
        ],
      };

  @override
  List<Object?> get props => [id, name, types];
}
