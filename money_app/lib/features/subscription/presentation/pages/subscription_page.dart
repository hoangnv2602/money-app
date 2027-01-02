import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/locale/system_names.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/plan/plan_limits.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/widgets/coming_soon_badge.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/legal_links.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../assistant/domain/entities/assistant_status.dart';
import '../../../assistant/presentation/cubit/assistant_status_cubit.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_plan.dart';
import '../cubit/plan_purchase_cubit.dart';
import '../cubit/subscription_cubit.dart';

/// Gói đang dùng và các gói mua được qua cửa hàng.
///
/// Gói nào cửa hàng chưa có giá (chưa tạo ở đó, server chưa cấu hình, hay không phải Android) thì ghi
/// "Sắp ra mắt" và không hiện giá.
class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final purchase = sl<PlanPurchaseCubit>();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SubscriptionCubit>()..loadSubscription()),
        BlocProvider.value(value: purchase),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<SubscriptionCubit, SubscriptionState>(
            listener: (_, state) {
              if (state is SubscriptionLoaded &&
                  (state.subscription == null || state.changeOptions.isNotEmpty)) {
                purchase.loadPrices(state.plans);
              }
            },
          ),
          BlocListener<PlanPurchaseCubit, PlanPurchaseState>(
            listenWhen: (before, after) => before.openedCount != after.openedCount,
            listener: (context, _) => context.read<SubscriptionCubit>().loadSubscription(),
          ),
        ],
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.upgradePlanPageTitle)),
          body: BlocBuilder<SubscriptionCubit, SubscriptionState>(
            builder: (context, state) {
              final store = context.watch<PlanPurchaseCubit>().state;
              if (state is SubscriptionInitial || state is SubscriptionLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final active = state is SubscriptionLoaded ? state.subscription : null;
              final from = state is SubscriptionLoaded ? state.changeableFrom : null;
              final changes = state is SubscriptionLoaded
                  ? state.changeOptions
                        .where((p) => store.prices.containsKey(p.googlePlayProductId))
                        .toList()
                  : const <SubscriptionPlanOption>[];
              final cards = state is SubscriptionLoaded
                  ? [
                      // Gói đang dùng đã nằm ở tiêu đề.
                      if (active == null) ..._buildCategory(l10n, null, state.plans, store),
                      if (changes.isNotEmpty) ...[
                        ..._buildCategory(l10n, null, changes, store, from: from),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            l10n.changePlanNote,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      ..._buildCategory(l10n, state.bankLinkingSubscription, const [], store),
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
                  if (active != null || store.prices.isEmpty) const SizedBox(height: 8),
                  if (active != null || store.prices.isEmpty)
                    Text(
                      active == null
                          ? l10n.plansComingSoonMessage
                          : l10n.expiresOn(AppDateFormat.date(active.endDate.toLocal())),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textSecondary),
                    ),
                  const SizedBox(height: 24),
                  _PlanComparison(
                    maxDevices: switch (state) {
                      SubscriptionLoaded(:final plans) when plans.isNotEmpty =>
                        plans.first.maxDevices,
                      _ => 5,
                    },
                  ),
                  const SizedBox(height: 16),
                  if (store.message case final message?) ...[
                    _StoreMessage(message),
                    const SizedBox(height: 12),
                  ],
                  ...cards,
                  if (active == null ? store.prices.isNotEmpty : changes.isNotEmpty)
                    _StoreTerms(isBusy: store.isBusy),
                  if (active?.isFromGooglePlay ?? false)
                    TextButton(onPressed: _openGooglePlay, child: Text(l10n.manageInGooglePlay)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCategory(
    AppLocalizations l10n,
    Subscription? active,
    List<SubscriptionPlanOption> plans,
    PlanPurchaseState store, {
    SubscriptionPlanOption? from,
  }) {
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
          trailing: store.prices.containsKey(plan.googlePlayProductId)
              ? const SizedBox.shrink()
              : const ComingSoonBadge(),
          footer: switch (store.prices[plan.googlePlayProductId]) {
            final price? => _BuyRow(
              price: plan.planType == 'Yearly'
                  ? l10n.pricePerYear(price)
                  : l10n.pricePerMonth(price),
              label: from == null ? l10n.subscribePlan : l10n.changePlan,
              onBuy: store.isBusy
                  ? null
                  : () => from == null
                        ? sl<PlanPurchaseCubit>().buy(plan.googlePlayProductId!)
                        : sl<PlanPurchaseCubit>().change(plan, from: from),
            ),
            null => null,
          },
        ),
    ];
  }

  Widget _buildCard({
    required String title,
    required Widget trailing,
    String? detail,
    Widget? footer,
    bool isActive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isActive ? AppTheme.primaryColor : AppTheme.borderColor),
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
              style: TextStyle(fontSize: 13, height: 1.4, color: AppTheme.textSecondary),
            ),
          ],
          ?footer,
        ],
      ),
    );
  }

  Future<void> _openGooglePlay() async {
    final uri = Uri.parse(
      'https://play.google.com/store/account/subscriptions?package=com.supperapp.money_app',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      AppLog.error('Không mở được Google Play: $e');
    }
  }
}

class _BuyRow extends StatelessWidget {
  final String price;
  final String label;
  final VoidCallback? onBuy;

  const _BuyRow({required this.price, required this.label, required this.onBuy});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            price,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: onBuy,
          // Kiểu chung của app kéo nút rộng hết dòng.
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          child: Text(label),
        ),
      ],
    ),
  );
}

/// Cửa hàng bắt nói rõ việc tự gia hạn và cách huỷ ngay cạnh nút mua.
class _StoreTerms extends StatelessWidget {
  final bool isBusy;

  const _StoreTerms({required this.isBusy});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(
          l10n.planAutoRenews,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, height: 1.4, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: isBusy ? null : sl<PlanPurchaseCubit>().restore,
          child: Text(l10n.restorePurchase),
        ),
        if (hasLegalPages)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => openLegal(context, LegalDocument.terms),
                child: Text(l10n.termsOfUse),
              ),
              TextButton(
                onPressed: () => openLegal(context, LegalDocument.privacy),
                child: Text(l10n.privacyPolicy),
              ),
            ],
          ),
      ],
    );
  }
}

class _StoreMessage extends StatelessWidget {
  final String message;

  const _StoreMessage(this.message);

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppTheme.primaryColor.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(message, style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textPrimary)),
  );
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
                Text(
                  perk,
                  style: TextStyle(fontSize: 14, height: 1.3, color: AppTheme.textPrimary),
                ),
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
        SizedBox(
          width: _columnWidth,
          child: Center(child: free),
        ),
        SizedBox(
          width: _columnWidth,
          child: Center(child: premium),
        ),
      ],
    ),
  );
}
