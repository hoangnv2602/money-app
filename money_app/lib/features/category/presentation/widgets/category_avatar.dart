import 'package:flutter/material.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/category_glyph.dart';
import '../../domain/entities/category.dart';

/// Hình của danh mục, tô bằng màu đã lưu của chính nó.
class CategoryAvatar extends StatelessWidget {
  final Category category;
  final double size;

  const CategoryAvatar({super.key, required this.category, this.size = 40});

  @override
  Widget build(BuildContext context) =>
      CategoryIconTile(category.icon, color: parseCategoryColor(category.color), size: size);
}
