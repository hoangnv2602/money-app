import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'category_icon_set.dart';

/// Tên icon có hình để vẽ. Tên cũ thì đổi sang tên mới, tên lạ thì về hình mặc định.
String categoryIconName(String? icon) {
  final name = categoryIconAliases[icon] ?? icon;
  return categoryIconArt.containsKey(name) ? name! : 'category';
}

/// Màu riêng của từng icon. Người dùng chỉ chọn icon, màu đi theo icon.
String categoryIconColor(String? icon) => categoryIconArt[categoryIconName(icon)]!.color;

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
