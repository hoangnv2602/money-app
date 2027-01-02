import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'category_glyph.dart';
import 'money_text.dart';

/// Một danh mục và phần của nó trong tổng. Thanh nằm riêng một dòng với số phần trăm có bề rộng cố
/// định: đặt cạnh số tiền thì mỗi dòng một chiều dài, hết so sánh được với nhau.
class CategoryShareRow extends StatelessWidget {
  final String? icon;
  final String name;
  final String amount;
  final double percent;
  final Color color;

  const CategoryShareRow({
    super.key,
    required this.icon,
    required this.name,
    required this.amount,
    required this.percent,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CategoryIconTile(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  MoneyText(
                    amount,
                    maxShare: 0.45,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (percent / 100).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: AppTheme.borderColor,
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.textScalerOf(context).scale(40),
                    child: Text(
                      '${percent.toStringAsFixed(0)}%',
                      textAlign: TextAlign.end,
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
