import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Biểu đồ cột đơn giản: mỗi giá trị một cột, cao theo tỉ lệ với giá trị lớn nhất.
///
/// Không vẽ trục Y kèm mốc số như bản thiết kế gốc — với tối đa sáu cột và nhãn ngay
/// dưới mỗi cột, việc đọc giá trị chính xác đã có ở danh sách bên dưới biểu đồ; thêm
/// trục cho đúng số "đẹp" (nice numbers) tốn công vẽ hơn nhiều so với giá trị mang lại.
class SimpleBarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final Color color;
  final double height;

  const SimpleBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.color = AppTheme.errorColor,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<double>(0, (max, v) => v > max ? v : max);
    const barAreaHeight = 24.0;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: maxValue <= 0
                          ? 0
                          : (values[i] / maxValue) * (height - barAreaHeight),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
