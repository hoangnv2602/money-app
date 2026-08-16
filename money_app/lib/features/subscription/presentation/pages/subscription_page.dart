import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/subscription_plan.dart';
import '../cubit/subscription_cubit.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {

  late final SubscriptionCubit _subscriptionCubit;
  @override
  void initState() {
    super.initState();
    _subscriptionCubit = sl<SubscriptionCubit>()..loadSubscription();
    Future.microtask(() => _subscriptionCubit.loadSubscription());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SubscriptionCubit>.value(
      value: _subscriptionCubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Subscription')),
        body: BlocBuilder<SubscriptionCubit, SubscriptionState>(
          builder: (context, state) {
            if (state is SubscriptionLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is SubscriptionUpgrading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Upgrading your account...'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.workspace_premium,
                      size: 80, color: Color(0xFFFFD700)),
                  const SizedBox(height: 24),
                  Text(
                    'Upgrade to Pro',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unlock all premium features',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                  ),
                  const SizedBox(height: 40),
                  _buildPlanCard(
                    title: 'Free',
                    price: '₫0',
                    features: [
                      '1 Wallet',
                      'Basic Transactions',
                      '5 Categories',
                    ],
                    isSelected: true,
                    onTap: null,
                  ),
                  const SizedBox(height: 16),
                  _buildPlanCard(
                    title: 'Pro',
                    price: '₫99,000/mo',
                    features: [
                      'Unlimited Wallets',
                      'Advanced Analytics',
                      'Unlimited Categories',
                      'Export Data',
                      'Priority Support',
                    ],
                    isSelected: false,
                    onTap: () => _upgrade(
                      context,
                      state is SubscriptionLoaded ? state.plans : const [],
                    ),
                  ),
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

  /// Gói do admin cấu hình nên phải cho người dùng chọn, không thể gọi "nâng lên Pro"
  /// chung chung — API cần đúng id của gói.
  void _upgrade(BuildContext context, List<SubscriptionPlanOption> plans) {
    if (plans.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hiện chưa có gói nào để đăng ký.')),
      );
      return;
    }

    final currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chọn gói'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: plans
              .map((plan) => ListTile(
                    title: Text(plan.name),
                    subtitle: Text(plan.description ?? '${plan.durationDays} ngày'),
                    trailing: Text(currency.format(plan.effectivePrice)),
                    onTap: () {
                      Navigator.pop(ctx);
                      _subscriptionCubit.subscribe(plan.id);
                    },
                  ))
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Huỷ'),
          ),
        ],
      ),
    );
  }
}