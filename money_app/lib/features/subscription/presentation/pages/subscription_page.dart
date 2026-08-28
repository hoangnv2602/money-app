import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/subscription_categories.dart';
import '../../domain/entities/subscription_plan.dart';
import '../cubit/subscription_cubit.dart';
import '../../../../l10n/app_localizations.dart';

class SubscriptionPage extends StatefulWidget {
  /// 'App' | 'BankLinking' — xem [SubscriptionCategories]. Quyết định gói nào được
  /// hỏi/hiển thị, vì hai loại độc lập nhau.
  final String category;

  const SubscriptionPage({super.key, this.category = SubscriptionCategories.app});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {

  late final SubscriptionCubit _subscriptionCubit;
  @override
  void initState() {
    super.initState();
    _subscriptionCubit = sl<SubscriptionCubit>()..loadSubscription(category: widget.category);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<SubscriptionCubit>.value(
      value: _subscriptionCubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.category == SubscriptionCategories.bankLinking
                ? l10n.bankLinkingPlanTitle
                : l10n.upgradePlanPageTitle,
          ),
        ),
        body: BlocBuilder<SubscriptionCubit, SubscriptionState>(
          builder: (context, state) {
            if (state is SubscriptionLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is SubscriptionUpgrading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(l10n.processingSubscription),
                  ],
                ),
              );
            }

            final subscription = state is SubscriptionLoaded ? state.subscription : null;
            final plans = state is SubscriptionLoaded ? state.plans : const <SubscriptionPlanOption>[];
            final isBankLinking = widget.category == SubscriptionCategories.bankLinking;
            final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    isBankLinking ? Icons.account_balance : Icons.workspace_premium,
                    size: 80,
                    color: const Color(0xFFFFD700),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isBankLinking ? l10n.bankLinkingHeading : l10n.upgradeAccountHeading,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isBankLinking ? l10n.bankLinkingSubtitle : l10n.upgradeSubtitle,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  if (subscription != null)
                    _buildPlanCard(
                      title: subscription.planName,
                      price: l10n.inUse,
                      features: [
                        l10n.expiresOn(
                            DateFormat('dd/MM/yyyy').format(subscription.endDate.toLocal())),
                      ],
                      isSelected: true,
                      onTap: null,
                    )
                  else if (plans.isEmpty)
                    Text(l10n.noPlansAvailable)
                  else
                    ...plans.map((plan) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildPlanCard(
                            title: plan.name,
                            price:
                                '${currency.format(plan.effectivePrice)}/${plan.planType == 'Yearly' ? l10n.perYear : l10n.perMonth}',
                            features: [
                              if (plan.description != null) plan.description!,
                            ],
                            isSelected: false,
                            onTap: () => _subscriptionCubit.subscribe(plan.id),
                          ),
                        )),
                  if (state is SubscriptionLoaded &&
                      (state.bankLinkingSubscription != null ||
                          state.bankLinkingPlans.isNotEmpty)) ...[
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.separatePlanNote,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (state.bankLinkingSubscription != null)
                      _buildPlanCard(
                        title: state.bankLinkingSubscription!.planName,
                        price: l10n.inUse,
                        features: [
                          l10n.expiresOn(DateFormat('dd/MM/yyyy')
                              .format(state.bankLinkingSubscription!.endDate.toLocal())),
                        ],
                        isSelected: true,
                        onTap: null,
                      )
                    else
                      ...state.bankLinkingPlans.map((plan) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildPlanCard(
                              title: plan.name,
                              price:
                                  '${currency.format(plan.effectivePrice)}/${plan.planType == 'Yearly' ? l10n.perYear : l10n.perMonth}',
                              features: [
                                if (plan.description != null) plan.description!,
                              ],
                              isSelected: false,
                              onTap: () => _subscriptionCubit.subscribe(plan.id),
                            ),
                          )),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String price,
    required List<String> features,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(price,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor)),
                ],
              ),
              const Divider(height: 24),
              ...features.map((f) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      Icon(Icons.check_circle,
                          color: AppTheme.successColor, size: 20),
                      const SizedBox(width: 8),
                      Text(f),
                    ]),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}