/// Trùng với `CreateCategoryRequest` bên api/src/DDD.Application.Contracts/Categories/.
class CreateCategoryRequest {
  final String name;
  final String icon;
  final String color;
  final String categoryGroupId;

  /// 1 = thu nhập, 2 = chi tiêu.
  final int transactionType;

  const CreateCategoryRequest({
    required this.name,
    required this.icon,
    required this.color,
    required this.categoryGroupId,
    required this.transactionType,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'icon': icon,
        'color': color,
        'categoryGroupId': categoryGroupId,
        'transactionType': transactionType,
      };
}
