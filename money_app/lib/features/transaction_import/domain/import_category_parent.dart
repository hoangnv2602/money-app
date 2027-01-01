import '../../../core/utils/vietnamese_text.dart';
import '../../category/domain/entities/category.dart';

/// Chọn danh mục cha cho danh mục sắp tạo lúc nhập file.
///
/// File của app khác chỉ ghi tên danh mục, không ghi cha con, nên nhập xong là vài chục danh
/// mục nằm ngang hàng. Không chắc thì để ở cấp cao nhất. Bản web: `importCategoryParent.ts`.
class ImportCategoryParent {
  const ImportCategoryParent._();

  static Category? of(String name, {required int type, required List<Category> categories}) {
    for (final (parent, phrases) in _rules) {
      if (!phrases.any((p) => VietnameseText.containsPhrase(name, p))) continue;

      final match = categories
          .where((c) => c.isSystem && c.isActive && c.isParent && c.type == type && c.name == parent)
          .firstOrNull;
      if (match != null) return match;
    }
    return null;
  }

  /// Cụm hẹp nghĩa đứng trước: "Sửa chữa nhà cửa" là nhà, "Sửa xe" là xe.
  static const _rules = <(String, List<String>)>[
    ('Hoá đơn & Tiện ích', [
      'hoá đơn', 'hóa đơn', 'tiền điện', 'tiền nước', 'internet', 'điện thoại', //
      'bill', 'bills', 'electricity', 'water', 'phone', 'utilities',
    ]),
    ('Nhà cửa', [
      'thuê nhà', 'nhà cửa', 'gia dụng', 'sửa nhà', 'tiền nhà', //
      'rent', 'rentals', 'home maintenance', 'houseware', 'mortgage',
    ]),
    ('Di chuyển', [
      'xăng', 'gửi xe', 'taxi', 'xe cộ', 'mua xe', 'bảo dưỡng xe', 'sửa xe', 'rửa xe', //
      'petrol', 'fuel', 'parking', 'parking fees', 'vehicle maintenance', 'car',
    ]),
    ('Sức khoẻ', [
      'thuốc', 'khám', 'bệnh viện', 'nha khoa', //
      'medicine', 'pharmacy', 'doctor', 'medical check-up', 'fitness',
    ]),
    ('Giáo dục', ['học phí', 'học tập', 'sách', 'khoá học', 'khóa học', 'tuition', 'books', 'courses']),
    ('Ăn uống', [
      'ăn trưa', 'ăn tối', 'ăn vặt', 'cà phê', 'cafe', 'nhà hàng', //
      'lunch', 'dinner', 'coffee', 'restaurants', 'restaurant',
    ]),
    ('Mua sắm', [
      'quần áo', 'phụ kiện', 'giày dép', 'đồ dùng cá nhân', 'mua sắm', 'làm đẹp', 'mỹ phẩm', //
      'clothing', 'clothes', 'footwear', 'accessories', 'personal items', 'makeup',
    ]),
    ('Giải trí', [
      'phim', 'phim ảnh', 'du lịch', 'trò chơi', 'giải trí', 'movies', 'games', 'travel', 'streaming service',
    ]),
    ('Thu nhập khác', ['bán đồ', 'được tặng', 'thu lãi', 'tiền lãi', 'selling', 'gifts', 'interest', 'collect interest']),
  ];
}
