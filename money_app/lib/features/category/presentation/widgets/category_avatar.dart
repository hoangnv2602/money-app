import 'package:flutter/material.dart';

import '../../../../core/utils/category_icons.dart';
import '../../domain/entities/category.dart';

/// Biểu tượng danh mục trong hình tròn tô màu của nó.
class CategoryAvatar extends StatelessWidget {
  final Category category;
  final double size;

  const CategoryAvatar({super.key, required this.category, this.size = 40});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: parseCategoryColor(category.color),
          shape: BoxShape.circle,
        ),
        child: Icon(categoryIcon(category.icon), color: Colors.white, size: size / 2),
      );
}
