import '../../../category/domain/entities/category.dart';
import '../entities/wallet.dart';

extension WalletCategories on Iterable<Category> {
  /// Danh mục đang bật ở [wallet]. [keep] luôn được giữ: giao dịch cũ có thể thuộc một danh mục
  /// vừa bị tắt, sửa nó mà danh mục tự biến mất là đổi dữ liệu của người dùng.
  List<Category> usableIn(Wallet? wallet, {String? keep}) => where(
        (c) => c.id == keep || !(wallet?.hiddenCategoryIds.contains(c.id) ?? false),
      ).toList();
}

/// Bật tắt danh mục ở một ví mà không để danh mục con đứng lẻ: bật con thì bật cả cha, tắt cha
/// thì tắt cả con.
class CategoryVisibility {
  const CategoryVisibility._();

  static List<String> toggle(
    Iterable<String> hidden,
    Iterable<Category> all,
    Category category, {
    required bool isOn,
  }) {
    final result = {...hidden};
    if (isOn) {
      result
        ..remove(category.id)
        ..remove(category.parentCategoryId);
    } else {
      result
        ..add(category.id)
        ..addAll(all.where((c) => c.parentCategoryId == category.id).map((c) => c.id));
    }
    return result.toList();
  }
}
