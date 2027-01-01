import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Một danh mục cha và các con: con thụt vào, nối với icon của cha bằng một đường nhánh.
///
/// Icon của [parent] phải rộng 40 và cách mép đầu dòng 12 thì nhánh mới mọc đúng giữa icon.
class CategoryFamilyCard extends StatelessWidget {
  final Widget parent;
  final List<Widget> children;

  /// Dòng ghi chú dưới cùng.
  final Widget? footer;

  const CategoryFamilyCard({super.key, required this.parent, this.children = const [], this.footer});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              parent,
              for (final (index, child) in children.indexed)
                CustomPaint(
                  painter: _BranchPainter(
                    color: AppTheme.borderColor,
                    isLast: index == children.length - 1,
                    direction: Directionality.of(context),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 52),
                    child: child,
                  ),
                ),
              ?footer,
              if (children.isNotEmpty) const SizedBox(height: 6),
            ],
          ),
        ),
      );
}

class _BranchPainter extends CustomPainter {
  final Color color;
  final bool isLast;
  final TextDirection direction;

  const _BranchPainter({required this.color, required this.isLast, required this.direction});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    double x(double start) => direction == TextDirection.rtl ? size.width - start : start;
    final middle = size.height / 2;

    canvas
      ..drawLine(Offset(x(32), 0), Offset(x(32), isLast ? middle : size.height), paint)
      ..drawLine(Offset(x(32), middle), Offset(x(50), middle), paint);
  }

  @override
  bool shouldRepaint(_BranchPainter old) =>
      old.color != color || old.isLast != isLast || old.direction != direction;
}
