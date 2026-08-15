import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/wallet.dart';
import '../cubit/wallet_cubit.dart';

class AddWalletPage extends StatelessWidget {
  const AddWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WalletCubit>(),
      child: const _AddWalletPageContent(),
    );
  }
}

class _AddWalletPageContent extends StatefulWidget {
  const _AddWalletPageContent();

  @override
  State<_AddWalletPageContent> createState() => _AddWalletPageContentState();
}

class _AddWalletPageContentState extends State<_AddWalletPageContent> {
  WalletType? _selectedType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Text('Đóng', style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Thêm Ví',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn loại ví',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: [
                  _buildWalletTypeCard(
                    type: WalletType.basic,
                    title: 'Ví cơ bản',
                    subtitle: 'Tiền mặt, thẻ ATM',
                    icon: Icons.account_balance_wallet_outlined,
                    color: const Color(0xFF22C55E),
                  ),
                  _buildWalletTypeCard(
                    type: WalletType.linked,
                    title: 'Ví liên kết',
                    subtitle: 'Ngân hàng, ví điện tử',
                    icon: Icons.link,
                    color: const Color(0xFF14B8A6),
                  ),
                  _buildWalletTypeCard(
                    type: WalletType.credit,
                    title: 'Ví tín dụng',
                    subtitle: 'Thẻ tín dụng',
                    icon: Icons.credit_card_outlined,
                    color: const Color(0xFFEC4899),
                  ),
                  _buildWalletTypeCard(
                    type: WalletType.savings,
                    title: 'Ví tiết kiệm',
                    subtitle: 'Tiền tiết kiệm',
                    icon: Icons.savings_outlined,
                    color: const Color(0xFFEF4444),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletTypeCard({
    required WalletType type,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedType == type;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedType = type);
        // Navigate to wallet form with selected type
        context.push('/home/wallet-form', extra: type).then((_) => context.pop());
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                Icon(Icons.help_outline, color: AppTheme.textSecondary.withValues(alpha: 0.5), size: 18),
              ],
            ),
            const Spacer(),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}