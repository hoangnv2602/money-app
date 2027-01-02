import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/category_share_row.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/home_cubit.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../pages/category_breakdown_detail_page.dart';
import '../pages/group_report_page.dart';
import '../../../../l10n/app_localizations.dart';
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

        // Đầu tháng chưa chi gì thì bỏ cả khối, một ô trống chỉ đẩy phần có ích xuống dưới.
        if (items.isEmpty) return const SizedBox.shrink();

        return Padding(padding: const EdgeInsets.only(bottom: 24), child: Column(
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
              decoration: AppTheme.cardDecoration,
              child: _buildContent(context, l10n, state, items, currencyCode),
            ),
          ],
        ));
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
    return CategoryShareRow(
      icon: item.icon,
      name: systemName(item.categoryName),
      amount: AppMoneyFormat.currency(item.amount, currencyCode),
      percent: item.percent,
      color: _parseColor(item.color),
    );
  }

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
