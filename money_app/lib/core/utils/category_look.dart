import 'category_icon_set.dart';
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
  static final _guesses = <String, ({String? icon})>{};

  static (String icon, String color) of(String? name, String? icon, String? color) {
    if (name == null || (icon != null && icon.isNotEmpty && icon != defaultIcon)) {
      // Nền của hình và lát trong biểu đồ phải cùng màu, nên bỏ qua màu đã lưu từ trước.
      return icon == null || categoryIconName(icon) == defaultIcon
          ? (icon ?? defaultIcon, color ?? '#94A3B8')
          : (icon, categoryIconColor(icon));
    }
    return _cache[name] ??= _guess(name);
  }

  /// Icon đoán theo tên, null = không đoán được.
  static String? guess(String name) => (_guesses[name] ??= (
        icon: categoryIconRules
            .where((rule) => rule.$2.any((phrase) => VietnameseText.containsPhrase(name, phrase)))
            .firstOrNull
            ?.$1,
      ))
      .icon;

  static (String, String) _guess(String name) {
    if (guess(name) case final icon?) return (icon, categoryIconColor(icon));

    // Không đoán được thì ít nhất mỗi danh mục một màu, và lần nào mở cũng đúng màu đó.
    final seed = name.codeUnits.fold(0, (sum, unit) => (sum * 31 + unit) & 0xFFFFFF);
    return (defaultIcon, _palette[seed % _palette.length]);
  }

  static const _palette = [
    '#0EA5E9', '#14B8A6', '#8B5CF6', '#EC4899', '#F59E0B', '#6366F1', '#10B981', '#F97316', //
  ];
}
