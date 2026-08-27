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
    'handshake' => Icons.handshake_outlined,
    'star' => Icons.star_outline,
    'movie' => Icons.movie_outlined,
    'child_care' => Icons.child_care_outlined,
    'payments' => Icons.payments_outlined,
    _ => Icons.category_outlined,
  };
}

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
