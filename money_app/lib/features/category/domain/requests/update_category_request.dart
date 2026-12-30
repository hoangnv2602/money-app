/// Trùng với `UpdateCategoryRequest` bên api/src/DDD.Application.Contracts/Categories/.
///
/// Trường nào null là "không đổi". Nhóm và loại thu/chi không đổi được sau khi tạo.
class UpdateCategoryRequest {
  final String? name;
  final String? icon;
  final String? color;

  /// False = ẩn khỏi các màn chọn; giao dịch cũ vẫn giữ tên danh mục.
  final bool? isActive;

  const UpdateCategoryRequest({this.name, this.icon, this.color, this.isActive});

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (icon != null) 'icon': icon,
        if (color != null) 'color': color,
        if (isActive != null) 'isActive': isActive,
      };
}
