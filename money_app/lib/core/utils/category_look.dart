import 'vietnamese_text.dart';

/// Icon và màu suy ra từ tên, cho danh mục chưa ai chọn hình.
///
/// Nhập từ app khác chỉ có tên danh mục, nên cả sổ từng hiện đúng một icon tím và phải đọc
/// từng dòng mới biết khoản gì. Chỉ đổi lúc hiện ra, không ghi lên máy chủ; người dùng đã tự
/// chọn icon thì giữ nguyên.
class CategoryLook {
  const CategoryLook._();

  static const defaultIcon = 'category';

  static final _cache = <String, (String, String)>{};

  static (String icon, String color) of(String? name, String? icon, String? color) {
    if (name == null || (icon != null && icon.isNotEmpty && icon != defaultIcon)) {
      return (icon ?? defaultIcon, color ?? '#94A3B8');
    }
    return _cache[name] ??= _guess(name);
  }

  static (String, String) _guess(String name) {
    for (final (icon, color, phrases) in _rules) {
      if (phrases.any((p) => VietnameseText.containsPhrase(name, p))) return (icon, color);
    }

    // Không đoán được thì ít nhất mỗi danh mục một màu, và lần nào mở cũng đúng màu đó.
    final seed = name.codeUnits.fold(0, (sum, unit) => (sum * 31 + unit) & 0xFFFFFF);
    return (defaultIcon, _palette[seed % _palette.length]);
  }

  static const _palette = [
    '#0EA5E9', '#14B8A6', '#8B5CF6', '#EC4899', '#F59E0B', '#6366F1', '#10B981', '#F97316', //
  ];

  /// Xét từ trên xuống: cụm hẹp nghĩa đứng trước ("điện thoại" trước "điện").
  static const _rules = <(String, String, List<String>)>[
    ('coffee', '#A16207', ['cà phê', 'cafe', 'coffee', 'trà', 'trà sữa', 'tea']),
    ('free_breakfast', '#FB923C', ['ăn sáng', 'breakfast']),
    ('local_gas_station', '#EF4444', ['xăng', 'xăng dầu', 'fuel', 'petrol', 'gas station']),
    ('local_parking', '#0EA5E9', ['gửi xe', 'giữ xe', 'parking']),
    ('build', '#64748B', ['bảo dưỡng', 'sửa chữa', 'sửa xe', 'repair', 'maintenance']),
    ('local_taxi', '#F59E0B', ['taxi', 'grab', 'uber']),
    ('flight', '#06B6D4', ['du lịch', 'về quê', 'travel', 'trip', 'vacation', 'flight']),
    ('smartphone', '#8B5CF6', ['điện thoại', 'phone', 'mobile']),
    ('wifi', '#3B82F6', ['internet', 'wifi']),
    ('computer', '#3B82F6', ['electric-hard-software', 'software', 'hardware', 'phần mềm', 'máy tính']),
    ('bolt', '#F59E0B', ['điện', 'tiền điện', 'electricity']),
    ('water_drop', '#0EA5E9', ['tiền nước', 'hoá đơn nước', 'hóa đơn nước', 'water']),
    ('credit_card', '#6366F1', ['trả góp', 'thẻ tín dụng', 'installment', 'credit card']),
    ('savings', '#10B981', ['tiết kiệm', 'bỏ heo', 'savings']),
    ('trending_up', '#0891B2', ['đầu tư', 'lãi', 'thu lãi', 'investment', 'interest', 'dividend']),
    ('receipt', '#64748B', ['hoá đơn', 'hóa đơn', 'bill', 'bills', 'utilities', 'tax', 'thuế']),
    ('church', '#64748B', ['tang lễ', 'hiếu hỉ', 'funeral']),
    ('favorite', '#EC4899', ['cưới', 'cưới hỏi', 'wedding']),
    ('volunteer_activism', '#F43F5E', ['từ thiện', 'quyên góp', 'charity', 'donation', 'donations']),
    ('card_giftcard', '#EC4899', ['quà', 'quà cáp', 'biếu', 'biếu tặng', 'được tặng', 'gift', 'gifts']),
    ('celebration', '#F43F5E', ['tết', 'tiệc', 'tiệc tùng', 'party', 'holiday']),
    ('restaurant', '#F97316', [
      'ăn', 'ăn uống', 'ăn trưa', 'ăn tối', 'food', 'lunch', 'dinner', 'restaurant', 'restaurants', 'dining',
    ]),
    ('shopping_cart', '#F59E0B', ['chợ', 'siêu thị', 'groceries', 'grocery']),
    ('checkroom', '#8B5CF6', ['quần áo', 'phụ kiện', 'giày', 'clothes', 'clothing', 'shoes']),
    ('spa', '#F472B6', ['làm đẹp', 'chăm sóc', 'beauty', 'personal care']),
    ('medical_services', '#10B981', [
      'thuốc', 'khám', 'khám chữa bệnh', 'bệnh viện', 'sức khoẻ', 'sức khỏe', 'health', 'medicine', 'doctor',
    ]),
    ('fitness_center', '#22C55E', ['thể thao', 'gym', 'sport', 'sports', 'fitness']),
    ('menu_book', '#A16207', ['sách', 'book', 'books']),
    ('school', '#6366F1', ['học', 'học phí', 'học tập', 'giáo dục', 'education', 'school', 'tuition']),
    ('movie', '#EC4899', ['giải trí', 'phim', 'entertainment', 'movie', 'movies']),
    ('sports_esports', '#8B5CF6', ['game', 'games', 'trò chơi']),
    ('child_care', '#F472B6', ['con cái', 'trẻ em', 'em bé', 'baby', 'kids', 'children']),
    ('pets', '#A16207', ['thú cưng', 'chó', 'mèo', 'pet', 'pets']),
    ('weekend', '#14B8A6', ['gia dụng', 'đồ gia dụng', 'đồ đạc', 'furniture']),
    ('home', '#EF4444', ['nhà', 'thuê nhà', 'nhà cửa', 'rent', 'home', 'house', 'housing']),
    ('family', '#F97316', ['gia đình', 'nội ngoại', 'bố mẹ', 'family']),
    ('groups', '#0EA5E9', ['giao lưu', 'bạn bè', 'quan hệ', 'friends', 'social']),
    ('directions_car', '#0EA5E9', ['xe', 'xe cộ', 'mua xe', 'di chuyển', 'car', 'transport', 'transportation']),
    ('work', '#22C55E', ['lương', 'thưởng', 'công ty', 'dự án', 'salary', 'bonus', 'business']),
    ('sell', '#22C55E', ['bán', 'bán đồ', 'selling', 'sale']),
    ('shopping_bag', '#8B5CF6', ['mua sắm', 'đồ dùng', 'shopping']),
    ('payments', '#84CC16', ['chi phí', 'tiền', 'phí', 'fees', 'expense', 'expenses']),
  ];
}
