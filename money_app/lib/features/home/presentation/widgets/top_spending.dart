import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/home_cubit.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../pages/category_breakdown_detail_page.dart';
import '../pages/group_report_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/locale/system_names.dart';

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
        final currencyCode = overview?.currency ?? FinanceService.defaultCurrency;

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
              child: _buildContent(context, l10n, state, items, currencyCode),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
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
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openCategory(context, items[i].categoryId),
            child: _buildSpendingItem(items[i], currencyCode),
          ),
        ],
      ],
    );
  }

  Future<void> _openCategory(BuildContext context, String categoryId) async {
    final periodIndex = homePeriodIndex(context);
    Category? category;
    try {
      final all = await sl<CategoryRepository>().getCategories();
      category = all.where((c) => c.id == categoryId).firstOrNull;
    } catch (e) {
      AppLog.info('Chưa tải được danh mục để mở báo cáo: $e');
    }
    if (!context.mounted) return;

    // Danh mục đã bị xoá thì vẫn mở được danh sách chung, không để bấm mà im lặng.
    if (category == null) {
      openHomeExpenseDetail(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupReportPage(
          initialPeriodIndex: periodIndex,
          initialCategory: category,
        ),
      ),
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
          child: Icon(categoryIcon(item.icon), color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                systemName(item.categoryName),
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
            MoneyText(
              maxShare: 0.45,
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
}

/// Home hiển thị theo (tháng, năm) chọn riêng chứ không theo chỉ số kỳ như sổ giao
/// dịch/báo cáo — quy đổi sang cùng chỉ số đó (0 = tương lai, 1 = tháng hiện tại) để
/// mở đúng kỳ đang xem trên trang chi tiết.
int homePeriodIndex(BuildContext context) {
  final cubit = context.read<HomeCubit>();
  final now = MonthStart.of(DateTime.now());
  final back = (now.year - cubit.year) * 12 + (now.month - cubit.month);

  return TransactionPeriod.current + back;
}

/// Mở báo cáo chi tiết khoản chi của tháng đang xem ở Trang chủ. Dùng chung cho mọi thẻ
/// có nút "Xem chi tiết".
void openHomeExpenseDetail(BuildContext context) {
  final periodIndex = homePeriodIndex(context);

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => CategoryBreakdownDetailPage(
        isIncomeSide: false,
        title: AppLocalizations.of(context)!.expenseDetailTitle,
        initialPeriodIndex: periodIndex,
      ),
    ),
  );
}
