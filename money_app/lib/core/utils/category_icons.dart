import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Đổi tên icon do server đặt thành icon của Flutter.
///
/// Gom về một chỗ vì trước đây mỗi màn hình chép lại một bản: thêm danh mục mới mà chỉ
/// sửa một bản thì màn hình kia hiện icon mặc định, và không ai để ý.
IconData categoryIcon(String? icon) {
  return switch (icon) {
    'school' => Icons.school_outlined,
    'shopping_bag' => Icons.shopping_bag_outlined,
    'receipt' || 'receipt_long' => Icons.receipt_long_outlined,
    'restaurant' => Icons.restaurant_outlined,
    'directions_car' => Icons.directions_car_outlined,
    'sports_esports' => Icons.sports_esports_outlined,
    'medical_services' || 'local_hospital' => Icons.medical_services_outlined,
    'home' => Icons.home_outlined,
    'work' => Icons.work_outlined,
    'card_giftcard' => Icons.card_giftcard_outlined,
    'trending_up' => Icons.trending_up,
    'house' => Icons.house_outlined,
    'borrow' => Icons.arrow_forward,
    'lend' => Icons.arrow_back,
    'repay' => Icons.call_made,
    'collect' => Icons.call_received,
    'coffee' => Icons.coffee_outlined,
    'free_breakfast' => Icons.free_breakfast_outlined,
    'shopping_cart' => Icons.shopping_cart_outlined,
    'handshake' => Icons.handshake_outlined,
    'star' => Icons.star_outline,
    'movie' => Icons.movie_outlined,
    'child_care' => Icons.child_care_outlined,
    'payments' => Icons.payments_outlined,
    'pets' => Icons.pets_outlined,
    'fitness_center' => Icons.fitness_center_outlined,
    'flight' => Icons.flight_outlined,
    'savings' => Icons.savings_outlined,
    'smartphone' => Icons.smartphone_outlined,
    'wifi' => Icons.wifi_outlined,
    'local_gas_station' => Icons.local_gas_station_outlined,
    'checkroom' => Icons.checkroom_outlined,
    'spa' => Icons.spa_outlined,
    'menu_book' => Icons.menu_book_outlined,
    'celebration' => Icons.celebration_outlined,
    'volunteer_activism' => Icons.volunteer_activism_outlined,
    'local_parking' => Icons.local_parking,
    'build' => Icons.build_outlined,
    'local_taxi' => Icons.local_taxi_outlined,
    'computer' => Icons.computer_outlined,
    'bolt' => Icons.bolt_outlined,
    'water_drop' => Icons.water_drop_outlined,
    'credit_card' => Icons.credit_card_outlined,
    'church' => Icons.local_florist_outlined,
    'favorite' => Icons.favorite_outline,
    'weekend' => Icons.weekend_outlined,
    'family' => Icons.family_restroom_outlined,
    'groups' => Icons.groups_outlined,
    'sell' => Icons.sell_outlined,
    _ => Icons.category_outlined,
  };
}

/// Icon người dùng chọn được khi tự tạo danh mục. Tên nào cũng phải có trong
/// [categoryIcon], không thì lưu xong hiện ra icon mặc định.
const pickableCategoryIcons = [
  'star', 'restaurant', 'coffee', 'shopping_bag', 'checkroom', 'home', //
  'receipt', 'wifi', 'smartphone', 'directions_car', 'local_gas_station', 'flight',
  'medical_services', 'fitness_center', 'spa', 'school', 'menu_book', 'movie',
  'sports_esports', 'child_care', 'pets', 'card_giftcard', 'celebration', 'volunteer_activism',
  'work', 'payments', 'trending_up', 'savings', 'handshake',
];

/// Màu danh mục do server gửi dạng "#RRGGBB".
Color parseCategoryColor(String? hex) {
  if (hex == null) return AppTheme.primaryColor;

  try {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  } catch (_) {
    // Màu hỏng thì dùng màu chủ đạo, đừng để cả màn hình sập vì một chuỗi sai.
    return AppTheme.primaryColor;
  }
}
