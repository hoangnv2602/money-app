/// Trùng với `CreateCategoryRequest` bên api/src/DDD.Application.Contracts/Categories/.
class CreateCategoryRequest {
  /// Id do máy sinh, để tạo được lúc không có mạng và gửi lại không ra hai bản.
  final String? id;
  final String name;
  final String icon;
  final String color;
  final String categoryGroupId;

  /// Null = danh mục cấp cao nhất. Cha phải cùng nhóm, cùng loại và chưa có cha.
  final String? parentCategoryId;

  /// 1 = thu nhập, 2 = chi tiêu.
  final int transactionType;

  const CreateCategoryRequest({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.categoryGroupId,
    this.parentCategoryId,
    required this.transactionType,
  });

  CreateCategoryRequest withId(String id) => CreateCategoryRequest(
        id: id,
        name: name,
        icon: icon,
        color: color,
        categoryGroupId: categoryGroupId,
        parentCategoryId: parentCategoryId,
        transactionType: transactionType,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'categoryGroupId': categoryGroupId,
        if (parentCategoryId != null) 'parentCategoryId': parentCategoryId,
        'transactionType': transactionType,
      };
}
