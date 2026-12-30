import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Biểu đồ cột hai chiều quanh mốc 0: cột thu đâm lên, cột chi đâm xuống — dùng cho
/// "Chi tiết thu nhập ròng", nơi cần so sánh thu/chi trong cùng một khoảng ngày thay vì
/// chỉ một chuỗi số dương như [SimpleBarChart].
class NetIncomeBarChart extends StatelessWidget {
  final List<double> incomeValues;
  final List<double> expenseValues;
  final List<String> labels;
  final double height;

  const NetIncomeBarChart({
    super.key,
    required this.incomeValues,
    required this.expenseValues,
    required this.labels,
    this.height = 220,
  });

  /// Làm tròn lên một mốc "đẹp" (1/2/5 × 10^n) để trục có số dễ đọc thay vì giá trị lẻ.
  double _niceCeil(double value) {
    if (value <= 0) return 1;

    var magnitude = 1.0;
    while (magnitude * 10 <= value) {
      magnitude *= 10;
    }
    final normalized = value / magnitude;
    final niceNormalized = normalized <= 1
        ? 1.0
        : normalized <= 2
        ? 2.0
        : normalized <= 5
        ? 5.0
        : 10.0;
    return niceNormalized * magnitude;
  }

  @override
  Widget build(BuildContext context) {
    final maxValue = [
      ...incomeValues,
      ...expenseValues,
    ].fold<double>(0, (max, v) => v > max ? v : max);
    final axisMax = _niceCeil(maxValue);
    const labelAreaHeight = 24.0;
    final chartHeight = height - labelAreaHeight;
    final halfHeight = chartHeight / 2;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            height: chartHeight,
            child: Stack(
              // Nhãn dưới cùng nằm ngang vạch đáy nên thò ra nửa chữ.
              clipBehavior: Clip.none,
              children: [
                _axisLabel(axisMax, 0),
                _axisLabel(axisMax / 2, halfHeight / 2),
                _axisLabel(0, halfHeight),
                _axisLabel(-axisMax / 2, halfHeight + halfHeight / 2),
                _axisLabel(-axisMax, chartHeight),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: chartHeight,
                  child: Stack(
                    children: [
                      _gridLine(0),
                      _gridLine(halfHeight / 2),
                      _gridLine(halfHeight),
                      _gridLine(halfHeight + halfHeight / 2),
                      _gridLine(chartHeight - 1),
                      Row(
                        children: [
                          for (var i = 0; i < labels.length; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: halfHeight,
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          height: axisMax <= 0
                                              ? 0
                                              : (incomeValues[i] / axisMax) *
                                                    halfHeight,
                                          decoration: const BoxDecoration(
                                            color: AppTheme.successColor,
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(3),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: halfHeight,
                                      child: Align(
                                        alignment: Alignment.topCenter,
                                        child: Container(
                                          height: axisMax <= 0
                                              ? 0
                                              : (expenseValues[i] / axisMax) *
                                                    halfHeight,
                                          decoration: const BoxDecoration(
                                            color: AppTheme.errorColor,
                                            borderRadius: BorderRadius.vertical(
                                              bottom: Radius.circular(3),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final label in labels)
                      Expanded(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _axisLabel(double value, double top) {
    return Positioned(
      top: (top - 6).clamp(0, double.infinity),
      right: 4,
      child: Text(
        _formatAxis(value),
        style: TextStyle(fontSize: 9, color: AppTheme.textSecondary),
      ),
    );
  }

  Widget _gridLine(double top) {
    return Positioned(
      top: top,
      left: 0,
      right: 0,
      child: Container(height: 1, color: AppTheme.borderColor),
    );
  }

  String _formatAxis(double value) {
    if (value == 0) return '0';

    final absValue = value.abs();
    final sign = value < 0 ? '-' : '';
    if (absValue >= 1000000000) {
      final billions = absValue / 1000000000;
      return '$sign${billions.toStringAsFixed(billions.truncateToDouble() == billions ? 0 : 1)}tỷ';
    }
    if (absValue >= 1000000) {
      final millions = absValue / 1000000;
      return '$sign${millions.toStringAsFixed(millions.truncateToDouble() == millions ? 0 : 1)}tr';
    }
    if (absValue >= 1000) {
      return '$sign${(absValue / 1000).toStringAsFixed(0)}k';
    }
    return '$sign${absValue.toStringAsFixed(0)}';
  }
}
