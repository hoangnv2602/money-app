/// Trùng với `UpdateCategoryRequest` bên api/src/DDD.Application.Contracts/Categories/.
///
/// Trường nào null là "không đổi". Nhóm và loại thu/chi không đổi được sau khi tạo.
class UpdateCategoryRequest {
  /// Gửi giá trị này là đưa danh mục ra cấp cao nhất; null thì giữ nguyên cha cũ.
  static const noParent = '00000000-0000-0000-0000-000000000000';

  final String? name;
  final String? icon;
  final String? color;
  final String? parentCategoryId;

  /// False = ẩn khỏi các màn chọn; giao dịch cũ vẫn giữ tên danh mục.
  final bool? isActive;

  const UpdateCategoryRequest({this.name, this.icon, this.color, this.parentCategoryId, this.isActive});

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (icon != null) 'icon': icon,
        if (color != null) 'color': color,
        if (parentCategoryId != null) 'parentCategoryId': parentCategoryId,
        if (isActive != null) 'isActive': isActive,
      };
}
