import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../cubit/home_cubit.dart';

class BalanceCard extends StatefulWidget {
  const BalanceCard({super.key});

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  /// Số ví hiện thẳng trên thẻ; phần còn lại xem trong bảng "Xem tất cả".
  static const _previewCount = 3;

  bool _isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    // Dùng chung cubit do MainPage cung cấp: mỗi widget tự tạo cubit riêng sẽ bắn
    // trùng request mỗi lần mở màn hình.
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, homeState) {
        return BlocBuilder<WalletCubit, WalletState>(
          builder: (context, walletState) {
            final currencyFormat = NumberFormat.currency(symbol: '₫', decimalDigits: 0);

            // Tổng số dư lấy từ API: đã tách theo loại tiền và đã trừ ví bị đánh dấu
            // loại khỏi tổng, thay vì cộng thẳng balance của mọi ví ở client.
            final overview = homeState is HomeLoaded ? homeState.overview : null;
            final totalBalance = overview?.primaryBalance ?? 0;
            final otherBalances = overview?.otherBalances ?? const [];
            final excludedCount = overview?.excludedWalletCount ?? 0;

            final wallets = walletState is WalletLoaded ? walletState.wallets : <Wallet>[];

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
                  Text(
                    // Nói rõ vì sao con số này nhỏ hơn tổng ở màn sổ giao dịch.
                    excludedCount > 0
                        ? 'Tổng số dư (chưa gồm $excludedCount ví ẩn)'
                        : 'Tổng số dư',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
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
              // Ví ngoại tệ hiện thành dòng riêng — không quy đổi vì app không có tỷ giá.
              if (_isBalanceVisible && otherBalances.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    otherBalances
                        .map((b) => '${NumberFormat.decimalPattern().format(b.total)} ${b.currency}')
                        .join('  •  '),
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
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
                  // Chỉ hiện khi còn ví chưa lên thẻ — dưới ngưỡng thì thẻ đã hiện đủ,
                  // bấm vào chỉ thấy đúng danh sách vừa xem.
                  if (wallets.length > _previewCount)
                    GestureDetector(
                      onTap: () => _showAllWallets(context, wallets),
                      child: Text(
                        'Xem tất cả (${wallets.length})',
                        style: const TextStyle(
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
                        children: wallets
                            .take(_previewCount)
                            .map(_buildWalletItem)
                            .toList(),
                      ),
              ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildWalletItem(Wallet wallet) {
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
            _formatBalance(wallet),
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

  /// Số dư theo đúng loại tiền của ví — trước đây ví ngoại tệ cũng bị gắn ký hiệu ₫.
  String _formatBalance(Wallet wallet) {
    final amount = NumberFormat.decimalPattern().format(wallet.balance);
    return wallet.currency == 'VND' ? '$amount ₫' : '$amount ${wallet.currency}';
  }

  /// Danh sách đầy đủ, đặt trong bảng trượt để thẻ ở trang chủ không dài mãi theo
  /// số ví người dùng tạo.
  void _showAllWallets(BuildContext context, List<Wallet> wallets) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    Text(
                      'Ví của tôi (${wallets.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  children: wallets.map(_buildWalletItem).toList(),
                ),
              ),
            ],
          ),
        ),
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