import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/utils/category_icon_set.dart';
import 'package:money_app/core/utils/category_icons.dart';
import 'package:money_app/features/home/presentation/widgets/donut_chart.dart';

void main() {
  test('lát lấy màu icon, hai icon cùng màu vẫn phân biệt được', () {
    final icons = ['restaurant', 'coffee', 'movie', 'cake', 'restaurant', null];
    final colors = donutColors(icons);

    expect(colors.first, parseCategoryColor(categoryIconArt['restaurant']!.color));
    expect(colors[1], parseCategoryColor(categoryIconArt['coffee']!.color));
    expect(colors.toSet(), hasLength(icons.length));
  });

  test('nhiều danh mục hơn số màu thì vẫn đủ màu, không lỗi', () {
    expect(donutColors(List.filled(30, 'star')), hasLength(30));
  });
}
