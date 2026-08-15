import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class TopSpending extends StatefulWidget {
  const TopSpending({super.key});

  @override
  State<TopSpending> createState() => _TopSpendingState();
}

class _TopSpendingState extends State<TopSpending> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with title and link
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Chi tiêu nhiều nhất',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: const Text(
                'Xem chi tiết',
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Block content
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tabs
              TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: AppTheme.textSecondary,
                indicatorColor: AppTheme.primaryColor,
                tabs: const [
                  Tab(text: 'Tuần'),
                  Tab(text: 'Tháng'),
                ],
              ),
              const SizedBox(height: 16),
              // Spending list
              _buildSpendingItem(
                icon: Icons.school_outlined,
                category: 'Học tập / Phát triển',
                color: Colors.blue,
              ),
              const SizedBox(height: 12),
              _buildSpendingItem(
                icon: Icons.shopping_bag_outlined,
                category: 'Mua sắm',
                color: Colors.orange,
              ),
              const SizedBox(height: 12),
              _buildSpendingItem(
                icon: Icons.receipt_long_outlined,
                category: 'Hoá đơn',
                color: Colors.purple,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpendingItem({
    required IconData icon,
    required String category,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            category,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Icon(
          Icons.chevron_right,
          color: AppTheme.textSecondary,
          size: 20,
        ),
      ],
    );
  }
}