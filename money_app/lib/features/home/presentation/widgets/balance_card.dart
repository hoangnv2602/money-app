import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../wallet/domain/entities/wallet.dart';

class BalanceCard extends StatefulWidget {
  const BalanceCard({super.key});

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  bool _isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WalletCubit>()..loadWallets(),
      child: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, walletState) {
          final currencyFormat = NumberFormat.currency(symbol: '₫', decimalDigits: 0);

          double totalBalance = 0;
          List<Wallet> wallets = [];
          if (walletState is WalletLoaded) {
            totalBalance = walletState.totalBalance;
            wallets = walletState.wallets;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Balance amount with icons - no background
              Row(
                children: [
                  Text(
                    _isBalanceVisible ? currencyFormat.format(totalBalance) : '●●●●●●●●',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Toggle visibility icon - immediately after
                  GestureDetector(
                    onTap: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Icon(
                        _isBalanceVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppTheme.textSecondary,
                        size: 22,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Search icon
                  GestureDetector(
                    onTap: () {},
                    child: const Icon(
                      Icons.search,
                      color: AppTheme.textSecondary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Notification icon
                  GestureDetector(
                    onTap: () {},
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: AppTheme.textSecondary,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Label with help icon
              Row(
                children: [
                  const Text(
                    'Tổng số dư',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => _showBalanceHelp(context),
                    child: const Icon(
                      Icons.help_outline,
                      color: AppTheme.textSecondary,
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // My wallets section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ví của tôi',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // TODO: Navigate to all wallets
                    },
                    child: const Text(
                      'Xem tất cả',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Wallets list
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
                child: wallets.isEmpty
                    ? const Center(
                        child: Text(
                          'Chưa có ví nào',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : Column(
                        children: wallets.map((wallet) {
                          return _buildWalletItem(wallet, currencyFormat);
                        }).toList(),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWalletItem(Wallet wallet, NumberFormat currencyFormat) {
    final isPositive = wallet.balance >= 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.account_balance_wallet,
              color: AppTheme.primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              wallet.name,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            currencyFormat.format(wallet.balance),
            style: TextStyle(
              color: isPositive ? AppTheme.textPrimary : Colors.red,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showBalanceHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tổng số dư'),
        content: const Text('Đây là tổng số dư của tất cả các ví của bạn.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}