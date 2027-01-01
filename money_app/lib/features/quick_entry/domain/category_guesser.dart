import '../../category/domain/entities/category.dart';
import '../../transaction/domain/entities/transaction.dart';
import '../../../core/locale/app_text.dart';
import '../../../core/locale/system_names.dart';
import '../../../core/utils/vietnamese_text.dart';
import 'local_entry_rules.dart';
import 'quick_entry_languages.dart';

/// Đoán danh mục từ câu ghi nhanh. Không chắc thì trả null để người dùng tự chọn.
class CategoryGuesser {
  const CategoryGuesser._();

  /// Theo tên danh mục có sẵn của app. Danh mục người dùng tự tạo thì nhận ra bằng tên và
  /// bằng những gì họ từng ghi.
  static const _keywords = <String, List<String>>{
    'Ăn sáng': ['phở', 'bún', 'xôi', 'bánh mì', 'hủ tiếu', 'bánh cuốn'],
    'Ăn uống': [
      'ăn', 'cơm', 'cà phê', 'cafe', 'coffee', 'trà', 'trà sữa', 'trà đá', 'nước ngọt',
      'nước mía', 'sinh tố', 'bia', 'nhậu', 'lẩu', 'nướng', 'pizza', 'gà rán', 'chè', 'kem',
    ],
    'Đi chợ': ['chợ', 'siêu thị', 'rau', 'thịt', 'cá', 'trứng', 'gạo', 'trái cây', 'winmart'],
    'Di chuyển': [
      'xăng', 'grab', 'taxi', 'xe ôm', 'gửi xe', 'giữ xe', 'rửa xe', 'sửa xe', 'vé xe',
      'xe buýt', 'vé máy bay', 'vé tàu', 'phí cầu đường',
    ],
    'Mua sắm': [
      'quần', 'áo', 'giày', 'dép', 'túi', 'mỹ phẩm', 'son', 'shopee', 'lazada', 'tiki',
    ],
    'Hoá đơn & Tiện ích': [
      'điện', 'tiền điện', 'tiền nước', 'điện nước', 'internet', 'wifi', 'gas', 'truyền hình',
      'nạp điện thoại', 'cước điện thoại', 'netflix', 'youtube', 'spotify',
    ],
    'Nhà cửa': ['tiền nhà', 'thuê nhà', 'tiền trọ', 'phòng trọ', 'chung cư', 'sửa nhà'],
    'Sức khoẻ': ['thuốc', 'khám', 'khám bệnh', 'bệnh viện', 'nha khoa', 'gym', 'viện phí'],
    'Giải trí': ['phim', 'xem phim', 'karaoke', 'game', 'du lịch', 'khách sạn'],
    'Giáo dục': ['học phí', 'sách', 'khoá học', 'khóa học', 'học thêm'],
    'Con cái': ['bỉm', 'tã', 'sữa bột', 'đồ chơi', 'cho con'],
    'Đầu tư': ['cổ phiếu', 'chứng khoán', 'chứng chỉ quỹ', 'mua vàng'],
    'Lương': ['nhận lương', 'lĩnh lương'],
    'Thu nhập khác': ['lì xì', 'hoàn tiền', 'tiền lãi', 'bán đồ', 'được tặng'],
  };

  static const _englishKeywords = <String, List<String>>{
    'Ăn sáng': [
      'breakfast', 'bagel', 'cereal',
    ],
    'Ăn uống': [
      'food', 'lunch', 'dinner', 'tea', 'restaurant', 'beer', 'drinks', 'snack', 'snacks',
      'burger', 'sushi', 'takeaway', 'takeout', 'starbucks', 'mcdonalds',
    ],
    'Đi chợ': [
      'groceries', 'grocery', 'supermarket', 'vegetables', 'fruit', 'milk', 'eggs', 'walmart',
      'costco', 'tesco', 'aldi', 'lidl',
    ],
    'Di chuyển': [
      'petrol', 'fuel', 'gas station', 'uber', 'lyft', 'bus', 'train', 'subway', 'metro',
      'parking', 'flight', 'flights', 'toll', 'car wash',
    ],
    'Mua sắm': [
      'clothes', 'shoes', 'shirt', 'dress', 'makeup', 'amazon', 'ebay', 'ikea',
    ],
    'Hoá đơn & Tiện ích': [
      'bill', 'bills', 'electricity', 'electric bill', 'water bill', 'phone bill', 'gas bill',
      'utilities',
    ],
    'Nhà cửa': [
      'rent', 'mortgage', 'furniture',
    ],
    'Sức khoẻ': [
      'medicine', 'pharmacy', 'doctor', 'dentist', 'hospital',
    ],
    'Giải trí': [
      'movie', 'movies', 'cinema', 'concert', 'games', 'hotel', 'vacation', 'holiday', 'travel',
    ],
    'Giáo dục': [
      'tuition', 'book', 'books', 'course', 'school',
    ],
    'Con cái': [
      'diapers', 'nappies', 'toys', 'daycare', 'babysitter',
    ],
    'Đầu tư': [
      'stocks', 'shares', 'crypto', 'bonds',
    ],
    'Lương': [
      'paycheck', 'payday', 'wages',
    ],
    'Thu nhập khác': [
      'refund', 'cashback', 'interest',
    ],
  };

  static Category? guess(
    String note, {
    required List<Category> categories,
    required List<Transaction> history,
    String? language,
  }) {
    final local = LocalEntryRules.languageOf(language ?? appText.localeName);
    if (note.trim().isEmpty) return null;

    final byId = {for (final c in categories.where((c) => c.isActive)) c.id: c};
    final folded = VietnameseText.fold(note.trim());
    final recent = history
        .where((t) => byId.containsKey(t.categoryId) && (t.note?.trim().isNotEmpty ?? false))
        .toList()
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

    // Đã từng ghi y hệt thì theo đúng cách người dùng xếp lần đó, kể cả khi khác từ khoá.
    for (final t in recent) {
      if (VietnameseText.fold(t.note!.trim()) == folded) return byId[t.categoryId];
    }

    // Cụm dài hơn nói rõ hơn: "tiền nước" thắng "nước", "đi chợ" thắng "ăn". Dài bằng nhau thì danh mục người dùng
    // tự tạo thắng: đã lập riêng "Cà phê" là không muốn cà phê rơi vào "Ăn uống".
    Category? best;
    var bestLength = 0;
    for (final category in byId.values) {
      final phrases = [
        category.name,
        if (category.isSystem) ...[
          systemName(category.name),
          // Từ tiếng Việt bỏ dấu ra "an", "ta", "ca": người Đức, người Tây Ban Nha gõ câu nào cũng trúng.
          if (local == null)
            ...?_keywords[category.name]
          else ...[
            ...?local.keywords[category.name],
            ...?quickEntryCommonKeywords[category.name],
          ],
          ?englishCategoryName(category.name),
          ...?_englishKeywords[category.name],
        ],
      ];
      for (final phrase in phrases) {
        final better = phrase.length > bestLength ||
            (phrase.length == bestLength && !category.isSystem && best!.isSystem);
        if (better && VietnameseText.containsPhrase(note, phrase, ignoreAccents: local != null)) {
          best = category;
          bestLength = phrase.length;
        }
      }
    }
    if (best != null) return best;

    // Gần giống một câu cũ: trùng quá nửa số từ của cả hai câu.
    final words = VietnameseText.words(note);
    var bestScore = 0.5;
    for (final t in recent) {
      final other = VietnameseText.words(t.note!);
      final score = words.intersection(other).length / words.union(other).length;
      if (score > bestScore) {
        bestScore = score;
        best = byId[t.categoryId];
      }
    }
    return best;
  }
}
