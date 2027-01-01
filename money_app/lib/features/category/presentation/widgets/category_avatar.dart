import 'package:flutter/material.dart';

import '../../../../core/utils/category_icons.dart';
import '../../domain/entities/category.dart';

/// Biểu tượng danh mục trong ô bo góc nhạt màu, cùng kiểu với danh sách giao dịch.
class CategoryAvatar extends StatelessWidget {
  final Category category;
  final double size;

  const CategoryAvatar({super.key, required this.category, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final color = parseCategoryColor(category.color);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(categoryIcon(category.icon), color: color, size: size / 2),
    );
  }
}
