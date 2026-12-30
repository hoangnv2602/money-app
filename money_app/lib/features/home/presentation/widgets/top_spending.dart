import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/home_cubit.dart';
import '../pages/category_breakdown_detail_page.dart';
import '../../../../l10n/app_localizations.dart';

/// Danh mục chi nhiều nhất trong tháng. Server đã gom nhóm và sắp xếp sẵn
/// (`/transactions/overview`), client chỉ hiển thị.
class TopSpending extends StatelessWidget {
  const TopSpending({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final overview = state is HomeLoaded ? state.overview : null;
        final items = overview?.topSpending ?? const <CategorySpending>[];
        final currencyCode = overview?.currency ?? 'VND';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.topSpending,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                GestureDetector(
                  onTap: () => openHomeExpenseDetail(context),
                  child: Text(
                    l10n.viewDetails,
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _buildContent(l10n, state, items, currencyCode),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(
    AppLocalizations l10n,
    HomeState state,
    List<CategorySpending> items,
    String currencyCode,
  ) {
    if (state is HomeLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            l10n.noExpensesThisMonth,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _buildSpendingItem(items[i], currencyCode),
        ],
      ],
    );
  }

  Widget _buildSpendingItem(CategorySpending item, String currencyCode) {
    final color = _parseColor(item.color);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_iconFor(item.icon), color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.categoryName,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: (item.percent / 100).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: AppTheme.borderColor,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AppMoneyFormat.currency(item.amount, currencyCode),
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${item.percent.toStringAsFixed(0)}%',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Màu danh mục do người dùng/admin đặt dạng '#RRGGBB'; hỏng thì về màu chủ đạo.
  Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppTheme.primaryColor;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primaryColor;
    }
  }

  IconData _iconFor(String? icon) {
    switch (icon) {
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'home':
        return Icons.home_outlined;
      case 'directions_car':
        return Icons.directions_car_outlined;
      case 'shopping_bag':
        return Icons.shopping_bag_outlined;
      case 'coffee':
        return Icons.coffee_outlined;
      case 'school':
        return Icons.school_outlined;
      case 'receipt_long':
        return Icons.receipt_long_outlined;
      case 'work':
        return Icons.work_outlined;
      case 'handshake':
        return Icons.handshake_outlined;
      case 'star':
        return Icons.star_outline;
      default:
        return Icons.category_outlined;
    }
  }
}

/// Mở báo cáo chi tiết khoản chi của tháng đang xem ở Trang chủ. Dùng chung cho mọi thẻ
/// có nút "Xem chi tiết".
///
/// Home hiển thị theo (tháng, năm) chọn riêng chứ không theo chỉ số kỳ như sổ giao
/// dịch/báo cáo — quy đổi sang cùng chỉ số đó (0 = tương lai, 1 = tháng hiện tại) để
/// mở đúng kỳ đang xem trên trang chi tiết.
void openHomeExpenseDetail(BuildContext context) {
  final cubit = context.read<HomeCubit>();
  final now = DateTime.now();
  final back = (now.year - cubit.year) * 12 + (now.month - cubit.month);

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => CategoryBreakdownDetailPage(
        isIncomeSide: false,
        title: AppLocalizations.of(context)!.expenseDetailTitle,
        initialPeriodIndex: TransactionPeriod.current + back,
      ),
    ),
  );
}
