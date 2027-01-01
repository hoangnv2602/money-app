import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/transaction_import/domain/import_category_parent.dart';

Category _system(String name, {int type = 2, String? parentId}) => Category(
    id: name, name: name, icon: 'x', color: '#000000', type: type, parentCategoryId: parentId);

void main() {
  final categories = [
    for (final name in [
      'Ăn uống', 'Di chuyển', 'Hoá đơn & Tiện ích', 'Nhà cửa', 'Mua sắm', 'Sức khoẻ', 'Giáo dục', 'Giải trí', //
    ])
      _system(name),
    _system('Thu nhập khác', type: 1),
  ];
  String? parentOf(String name, {int type = 2}) =>
      ImportCategoryParent.of(name, type: type, categories: categories)?.name;

  test('danh mục nhập từ file vào đúng cha', () {
    const cases = {
      'Ăn Trưa': 'Ăn uống',
      'Cà phê': 'Ăn uống',
      'Xăng dầu': 'Di chuyển',
      'Bảo dưỡng xe': 'Di chuyển',
      'Hoá đơn điện thoại': 'Hoá đơn & Tiện ích',
      'Sửa chữa nhà cửa': 'Nhà cửa',
      'Học phí': 'Giáo dục',
      'Thuốc': 'Sức khoẻ',
      'Quần áo': 'Mua sắm',
      'Petrol': 'Di chuyển',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(parentOf(key), value, reason: key);
    }
    expect(parentOf('Được tặng', type: 1), 'Thu nhập khác');
  });

  test('không chắc thì để ở cấp cao nhất, và không gắn nhầm thu với chi', () {
    expect(parentOf('Trả Góp'), isNull);
    expect(parentOf('Được tặng'), isNull);
    expect(parentOf('Ăn Trưa', type: 1), isNull);
  });
}
