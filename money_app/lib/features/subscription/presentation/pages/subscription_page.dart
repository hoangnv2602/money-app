import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/locale/system_names.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/plan/plan_limits.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/widgets/coming_soon_badge.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../assistant/domain/entities/assistant_status.dart';
import '../../../assistant/presentation/cubit/assistant_status_cubit.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_plan.dart';
import '../cubit/subscription_cubit.dart';

/// Gói đang dùng và các gói sắp mở bán.
///
/// Chưa có cổng thanh toán nên chỉ để xem: gói chưa có thì ghi "Sắp ra mắt", không hiện
/// giá vì giá chưa chốt. API cũng từ chối đăng ký, không chỉ ẩn nút ở đây.
class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<SubscriptionCubit>(
      create: (_) => sl<SubscriptionCubit>()..loadSubscription(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.upgradePlanPageTitle)),
        body: BlocBuilder<SubscriptionCubit, SubscriptionState>(
          builder: (context, state) {
            if (state is SubscriptionInitial || state is SubscriptionLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final active = state is SubscriptionLoaded ? state.subscription : null;
            final cards = state is SubscriptionLoaded
                ? [
                    // Gói đang dùng đã nằm ở tiêu đề.
                    if (active == null) ..._buildCategory(l10n, null, state.plans),
                    ..._buildCategory(
                      l10n,
                      state.bankLinkingSubscription,
                      const [],
                    ),
                  ]
                : const <Widget>[];

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 16),
                const AppIconTile(AppIcon.star, size: 72),
                const SizedBox(height: 16),
                Text(
                  active == null ? l10n.upgradeAccountHeading : systemName(active.planName),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (active != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.inUse,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  active == null
                      ? l10n.plansComingSoonMessage
                      : l10n.expiresOn(AppDateFormat.date(active.endDate.toLocal())),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                _PlanComparison(
                  maxDevices: switch (state) {
                    SubscriptionLoaded(:final plans) when plans.isNotEmpty => plans.first.maxDevices,
                    _ => 5,
                  },
                ),
                const SizedBox(height: 16),
                ...cards,
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildCategory(
    AppLocalizations l10n,
    Subscription? active,
    List<SubscriptionPlanOption> plans,
  ) {
    if (active != null) {
      return [
        _buildCard(
          title: systemName(active.planName),
          detail: l10n.expiresOn(AppDateFormat.date(active.endDate.toLocal())),
          isActive: true,
          trailing: Text(
            l10n.inUse,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
      ];
    }

    return [
      for (final plan in plans)
        _buildCard(
          title: systemName(plan.name),
          detail: plan.description == null ? null : systemName(plan.description!),
          trailing: const ComingSoonBadge(),
        ),
    ];
  }

  Widget _buildCard({
    required String title,
    required Widget trailing,
    String? detail,
    bool isActive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppTheme.primaryColor : AppTheme.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
          if (detail != null && detail.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              detail,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Gói miễn phí dừng ở đâu, Premium thêm được gì. Chỉ kể thứ server thật sự chặn theo gói.
class _PlanComparison extends StatelessWidget {
  final int maxDevices;

  const _PlanComparison({required this.maxDevices});

  static const _columnWidth = 76.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<AssistantStatusCubit, AssistantStatus>(
      bloc: sl<AssistantStatusCubit>(),
      builder: (context, assistant) {
        // (tên, số ở gói miễn phí, số ở Premium). Không có số: Premium mới có.
        final perks = <(String, String?, String?)>[
          (l10n.perkWallets, '${PlanLimits.free.maxWallets}', '∞'),
          (l10n.perkDevices, '${PlanLimits.freeDevices}', '$maxDevices'),
          (l10n.perkCategories, null, null),
          // Đọc thông báo ngân hàng ngay trên máy thì gói miễn phí cũng có.
          (l10n.bankLinks, null, null),
          if (assistant.isAvailable) (l10n.perkAi, null, null),
        ];
        return FormCard(
          children: [
            _buildRow(
              const SizedBox.shrink(),
              _buildHeading(l10n.freePlanShort, AppTheme.textSecondary),
              _buildHeading('Premium', AppTheme.primaryColor),
            ),
            for (final (perk, free, premium) in perks) ...[
              const FormDivider(indent: 16),
              _buildRow(
                Text(perk, style: TextStyle(fontSize: 14, height: 1.3, color: AppTheme.textPrimary)),
                free == null
                    ? Icon(Icons.remove, size: 18, color: AppTheme.textSecondary)
                    : Text(free, style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                premium == null
                    ? Icon(Icons.check_circle, size: 20, color: AppTheme.primaryColor)
                    : Text(
                        premium,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildHeading(String text, Color color) => Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
      );

  Widget _buildRow(Widget perk, Widget free, Widget premium) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
        child: Row(
          children: [
            Expanded(child: perk),
            SizedBox(width: _columnWidth, child: Center(child: free)),
            SizedBox(width: _columnWidth, child: Center(child: premium)),
          ],
        ),
      );
}
