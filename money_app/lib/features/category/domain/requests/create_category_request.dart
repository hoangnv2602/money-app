/// Trùng với `CreateCategoryRequest` bên api/src/DDD.Application.Contracts/Categories/.
class CreateCategoryRequest {
  /// Id do máy sinh, để tạo được lúc không có mạng và gửi lại không ra hai bản.
  final String? id;
  final String name;
  final String icon;
  final String color;
  final String categoryGroupId;

  /// 1 = thu nhập, 2 = chi tiêu.
  final int transactionType;

  const CreateCategoryRequest({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.categoryGroupId,
    required this.transactionType,
  });

  CreateCategoryRequest withId(String id) => CreateCategoryRequest(
        id: id,
        name: name,
        icon: icon,
        color: color,
        categoryGroupId: categoryGroupId,
        transactionType: transactionType,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'categoryGroupId': categoryGroupId,
        'transactionType': transactionType,
      };
}
