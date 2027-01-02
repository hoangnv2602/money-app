import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/utils/category_icons.dart';
import 'package:money_app/core/utils/category_look.dart';

void main() {
  String iconOf(String name) => CategoryLook.of(name, 'category', '#6366F1').$1;

  test('đoán icon theo tên, cụm hẹp nghĩa thắng', () {
    const cases = {
      'Cà phê': 'coffee',
      'Ăn Trưa': 'restaurant',
      'Xăng dầu': 'local_gas_station',
      'Gửi xe': 'local_parking',
      'Mua xe': 'directions_car',
      'Hoá đơn điện': 'bolt',
      'Hoá đơn điện thoại': 'smartphone',
      'Hoá đơn': 'receipt',
      'Gửi tiết kiệm': 'savings',
      'Bán đồ': 'sell',
      'Thuê nhà': 'home',
      'Groceries': 'shopping_cart',
      'Cắt tóc': 'haircut',
      'Bảo hiểm xe máy': 'insurance',
      'Mua xe máy': 'motorbike',
      'Thuế': 'tax',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(iconOf(key), value, reason: key);
    }
  });

  test('icon người dùng đã chọn thì giữ nguyên', () {
    expect(CategoryLook.of('Cà phê', 'star', '#000000'), ('star', categoryIconColor('star')));
  });

  test('tên lạ thì mỗi lần ra đúng một màu', () {
    expect(CategoryLook.of('Zxq', null, null), CategoryLook.of('Zxq', 'category', '#6366F1'));
    expect(iconOf('Zxq'), 'category');
  });
}
