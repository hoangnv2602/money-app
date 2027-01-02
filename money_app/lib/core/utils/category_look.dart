import 'category_icons.dart';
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
      // Nền của hình và lát trong biểu đồ phải cùng màu, nên bỏ qua màu đã lưu từ trước.
      return icon == null || categoryIconName(icon) == defaultIcon
          ? (icon ?? defaultIcon, color ?? '#94A3B8')
          : (icon, categoryIconColor(icon));
    }
    return _cache[name] ??= _guess(name);
  }

  static (String, String) _guess(String name) {
    for (final (icon, phrases) in _rules) {
      if (phrases.any((p) => VietnameseText.containsPhrase(name, p))) return (icon, categoryIconColor(icon));
    }

    // Không đoán được thì ít nhất mỗi danh mục một màu, và lần nào mở cũng đúng màu đó.
    final seed = name.codeUnits.fold(0, (sum, unit) => (sum * 31 + unit) & 0xFFFFFF);
    return (defaultIcon, _palette[seed % _palette.length]);
  }

  static const _palette = [
    '#0EA5E9', '#14B8A6', '#8B5CF6', '#EC4899', '#F59E0B', '#6366F1', '#10B981', '#F97316', //
  ];

  /// Xét từ trên xuống: cụm hẹp nghĩa đứng trước ("điện thoại" trước "điện").
  static const _rules = <(String, List<String>)>[
    ('dentist', ['nha khoa', 'răng', 'dentist', 'dental']),
    ('haircut', ['cắt tóc', 'làm tóc', 'haircut', 'hairdresser', 'barber']),
    ('insurance', ['bảo hiểm', 'insurance']),
    ('red_envelope', ['lì xì', 'mừng tuổi', 'lucky money']),
    ('cake', ['sinh nhật', 'birthday']),
    ('hotel', ['khách sạn', 'hotel']),
    ('laundry', ['giặt ủi', 'giặt là', 'laundry']),
    ('bus', ['xe buýt', 'xe khách', 'bus']),
    ('motorbike', ['xe máy', 'motorbike', 'motorcycle', 'scooter']),
    ('fine', ['tiền phạt', 'nộp phạt', 'fine', 'fines']),
    ('tax', ['thuế', 'tax', 'taxes']),
    ('gas', ['tiền gas', 'bình gas']),
    ('fruit', ['trái cây', 'hoa quả', 'fruit', 'fruits']),
    ('drinks', ['rượu bia', 'nhậu', 'beer', 'alcohol']),
    ('cosmetics', ['mỹ phẩm', 'makeup', 'cosmetics']),
    ('music', ['âm nhạc', 'music']),
    ('coffee', ['cà phê', 'cafe', 'coffee', 'trà', 'trà sữa', 'tea']),
    ('free_breakfast', ['ăn sáng', 'breakfast']),
    ('local_gas_station', ['xăng', 'xăng dầu', 'fuel', 'petrol', 'gas station']),
    ('local_parking', ['gửi xe', 'giữ xe', 'parking']),
    ('build', ['bảo dưỡng', 'sửa chữa', 'sửa xe', 'repair', 'maintenance']),
    ('local_taxi', ['taxi', 'grab', 'uber']),
    ('flight', ['du lịch', 'về quê', 'travel', 'trip', 'vacation', 'flight']),
    ('smartphone', ['điện thoại', 'phone', 'mobile']),
    ('wifi', ['internet', 'wifi']),
    ('computer', ['electric-hard-software', 'software', 'hardware', 'phần mềm', 'máy tính']),
    ('bolt', ['điện', 'tiền điện', 'electricity']),
    ('water_drop', ['tiền nước', 'hoá đơn nước', 'hóa đơn nước', 'water']),
    ('credit_card', ['trả góp', 'thẻ tín dụng', 'installment', 'credit card']),
    ('savings', ['tiết kiệm', 'bỏ heo', 'savings']),
    ('trending_up', ['đầu tư', 'lãi', 'thu lãi', 'investment', 'interest', 'dividend']),
    ('receipt', ['hoá đơn', 'hóa đơn', 'bill', 'bills', 'utilities']),
    ('church', ['tang lễ', 'hiếu hỉ', 'funeral']),
    ('favorite', ['cưới', 'cưới hỏi', 'wedding']),
    ('volunteer_activism', ['từ thiện', 'quyên góp', 'charity', 'donation', 'donations']),
    ('card_giftcard', ['quà', 'quà cáp', 'biếu', 'biếu tặng', 'được tặng', 'gift', 'gifts']),
    ('celebration', ['tết', 'tiệc', 'tiệc tùng', 'party', 'holiday']),
    ('restaurant', [
      'ăn', 'ăn uống', 'ăn trưa', 'ăn tối', 'food', 'lunch', 'dinner', 'restaurant', 'restaurants', 'dining',
    ]),
    ('shopping_cart', ['chợ', 'siêu thị', 'groceries', 'grocery']),
    ('checkroom', ['quần áo', 'phụ kiện', 'giày', 'clothes', 'clothing', 'shoes']),
    ('spa', ['làm đẹp', 'chăm sóc', 'beauty', 'personal care']),
    ('medical_services', [
      'thuốc', 'khám', 'khám chữa bệnh', 'bệnh viện', 'sức khoẻ', 'sức khỏe', 'health', 'medicine', 'doctor',
    ]),
    ('fitness_center', ['thể thao', 'gym', 'sport', 'sports', 'fitness']),
    ('menu_book', ['sách', 'book', 'books']),
    ('school', ['học', 'học phí', 'học tập', 'giáo dục', 'education', 'school', 'tuition']),
    ('movie', ['giải trí', 'phim', 'entertainment', 'movie', 'movies']),
    ('sports_esports', ['game', 'games', 'trò chơi']),
    ('child_care', ['con cái', 'trẻ em', 'em bé', 'baby', 'kids', 'children']),
    ('pets', ['thú cưng', 'chó', 'mèo', 'pet', 'pets']),
    ('weekend', ['gia dụng', 'đồ gia dụng', 'đồ đạc', 'furniture']),
    ('home', ['nhà', 'thuê nhà', 'nhà cửa', 'rent', 'home', 'house', 'housing']),
    ('family', ['gia đình', 'nội ngoại', 'bố mẹ', 'family']),
    ('groups', ['giao lưu', 'bạn bè', 'quan hệ', 'friends', 'social']),
    ('directions_car', ['xe', 'xe cộ', 'mua xe', 'di chuyển', 'car', 'transport', 'transportation']),
    ('work', ['lương', 'thưởng', 'công ty', 'dự án', 'salary', 'bonus', 'business']),
    ('sell', ['bán', 'bán đồ', 'selling', 'sale']),
    ('shopping_bag', ['mua sắm', 'đồ dùng', 'shopping']),
    ('payments', ['chi phí', 'tiền', 'phí', 'fees', 'expense', 'expenses']),
  ];
}
