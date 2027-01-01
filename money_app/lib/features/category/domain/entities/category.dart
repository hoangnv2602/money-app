import 'package:equatable/equatable.dart';
import '../../../../core/locale/system_names.dart';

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

  /// Danh mục có sẵn của app; false là do người dùng tự tạo nên sửa/xoá được.
  final bool isSystem;

  /// False = đang ẩn. Chỉ các màn chọn danh mục bỏ qua; báo cáo và giao dịch cũ vẫn
  /// cần nó để hiện tên.
  final bool isActive;

  /// Người đang chia sẻ ví cho mình, khi đây là danh mục riêng của họ; null = của mình hoặc
  /// có sẵn. Chỉ báo cáo và sổ giao dịch cần tới để hiện tên.
  final String? ownerId;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.type = 2, // default to expense
    this.groupName,
    this.parentCategoryId,
    this.parentCategoryName,
    this.isSystem = true,
    this.isActive = true,
    this.ownerId,
  });

  /// Tên để hiện ra. [name] là tên gốc, dùng để tìm và so sánh.
  String get label => isSystem ? systemName(name) : name;

  /// Danh mục cấp cao nhất, có thể có danh mục con — khác với "không có cha" đơn
  /// thuần vì còn cần phân biệt với danh mục con khi vẽ cây 2 cấp.
  bool get isParent => parentCategoryId == null;

  /// Chuyển sang cha khác, hoặc ra cấp cao nhất khi [parent] null.
  Category withParent(Category? parent) => Category(
        id: id,
        name: name,
        icon: icon,
        color: color,
        type: type,
        groupName: groupName,
        parentCategoryId: parent?.id,
        parentCategoryName: parent?.name,
        isSystem: isSystem,
        isActive: isActive,
        ownerId: ownerId,
      );

  Category copyWith({String? name, String? icon, String? color, bool? isActive}) => Category(
        id: id,
        name: name ?? this.name,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        type: type,
        groupName: groupName,
        parentCategoryId: parentCategoryId,
        parentCategoryName: parentCategoryName,
        isSystem: isSystem,
        isActive: isActive ?? this.isActive,
        ownerId: ownerId,
      );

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
      isSystem: json['isSystem'] as bool? ?? true,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        icon,
        color,
        type,
        groupName,
        parentCategoryId,
        parentCategoryName,
        isSystem,
        isActive,
        ownerId,
      ];
}

extension CategoryOwnership on Iterable<Category> {
  /// Danh mục mình dùng được trong ví của mình.
  List<Category> get mine => where((c) => c.ownerId == null).toList();

  /// Danh mục dùng được trong ví người khác chia sẻ: có sẵn, hoặc riêng của chủ ví. Danh mục
  /// riêng của mình thì không — chủ ví không có nó, và server cũng từ chối.
  List<Category> ofWalletOwner(String ownerId) =>
      where((c) => c.isSystem || c.ownerId == ownerId).toList();
}