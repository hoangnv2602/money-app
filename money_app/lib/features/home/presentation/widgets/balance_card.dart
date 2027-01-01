import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../wallet/presentation/pages/wallet_overview_page.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../cubit/home_cubit.dart';
import 'monthly_report.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

class BalanceCard extends StatefulWidget {
  /// Chèn giữa phần tổng số dư và danh sách ví.
  final Widget? betweenBalanceAndWallets;

  final VoidCallback? onSearch;
  final VoidCallback? onReminders;

  const BalanceCard({
    super.key,
    this.betweenBalanceAndWallets,
    this.onSearch,
    this.onReminders,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  static const double _walletCardWidth = 142;

  static final _heroSecondary = Colors.white.withValues(alpha: 0.8);

  bool _isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Dùng chung cubit do MainPage cung cấp: mỗi widget tự tạo cubit riêng sẽ bắn
    // trùng request mỗi lần mở màn hình.
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, homeState) {
        return BlocBuilder<WalletCubit, WalletState>(
          builder: (context, walletState) {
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
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  // Đậm hơn màu chính một bậc để chữ trắng đọc rõ.
                  gradient: const LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      // Nói rõ vì sao con số này nhỏ hơn tổng ở màn sổ giao dịch.
                                      excludedCount > 0
                                          ? l10n.totalBalanceExcluding(excludedCount)
                                          : l10n.totalBalance,
                                      style: TextStyle(color: _heroSecondary, fontSize: 13),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () => _showBalanceHelp(context),
                                    child: Icon(
                                      Icons.help_outline,
                                      color: _heroSecondary,
                                      size: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Flexible(
                                    child: MoneyText(
                                      // Chưa có số thì không hiện "0 đ": trông như mất hết tiền.
                                      overview == null
                                          ? '…'
                                          : _isBalanceVisible
                                              ? AppMoneyFormat.currency(totalBalance, overview.currency)
                                              : '●●●●●●●●',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
                                    child: Padding(
                                      padding: const EdgeInsetsDirectional.only(start: 8),
                                      child: Icon(
                                        _isBalanceVisible
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: _heroSecondary,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CircleIconButton(
                          onDark: true,
                          icon: Icons.search,
                          tooltip: l10n.searchTransactionsTooltip,
                          onPressed: widget.onSearch,
                        ),
                        const SizedBox(width: 4),
                        CircleIconButton(
                          onDark: true,
                          icon: Icons.notifications_outlined,
                          tooltip: l10n.remindersTitle,
                          onPressed: widget.onReminders,
                        ),
                      ],
                    ),
                    // Ví ngoại tệ hiện thành dòng riêng — không quy đổi vì app không có tỷ giá.
                    if (_isBalanceVisible && otherBalances.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          otherBalances
                              .map((b) => AppMoneyFormat.leftToRight('${AppMoneyFormat.decimal(b.total)} ${b.currency}'))
                              .join('  •  '),
                          style: TextStyle(color: _heroSecondary, fontSize: 13),
                        ),
                      ),
                    Divider(height: 33, color: Colors.white.withValues(alpha: 0.2)),
                    MonthlyReport(showAmounts: _isBalanceVisible),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ?widget.betweenBalanceAndWallets,
              // My wallets section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.myWallets,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Luôn hiện, kể cả khi thẻ đã đủ chỗ cho mọi ví — đây là lối vào duy
                  // nhất của màn "Ví Của Tôi" đầy đủ (thêm/sửa/ẩn ví) từ trang chủ.
                  GestureDetector(
                    onTap: () => _openWalletOverview(context),
                    child: Text(
                      l10n.viewAllCount(wallets.length),
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (wallets.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDecoration,
                  child: Center(
                    child: Text(
                      l10n.noWalletsYet,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              else
                // Không cắt theo khung: bóng của thẻ và phần thẻ đang cuộn dở phải tràn ra
                // tới mép màn hình thì mới thấy là còn cuộn được.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      for (final (index, wallet) in wallets.indexed) ...[
                        if (index > 0) const SizedBox(width: 12),
                        _buildWalletCard(
                          wallet,
                          () => _openWalletOverview(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Getter chứ không phải `static final`: tính một lần là giữ mãi màu của giao diện cũ.
  static BoxDecoration get _cardDecoration => AppTheme.cardDecoration;

  Widget _buildWalletCard(Wallet wallet, VoidCallback onTap) {
    final color = parseCategoryColor(wallet.color);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _walletCardWidth,
        padding: const EdgeInsets.all(12),
        decoration: _cardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(walletTypeIcon(wallet.walletType), color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              wallet.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                // Ẩn tổng mà vẫn để số dư từng ví thì cộng lại là ra.
                _isBalanceVisible ? _formatBalance(wallet) : '●●●●●●',
                style: TextStyle(
                  color: wallet.balance >= 0 ? AppTheme.textPrimary : AppTheme.errorColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Số dư theo đúng loại tiền của ví — trước đây ví ngoại tệ cũng bị gắn ký hiệu ₫.
  /// Đi qua [AppMoneyFormat.currency] để tôn trọng cả cài đặt "hiển thị đơn vị tiền tệ",
  /// không tự nối chuỗi ở đây nữa.
  String _formatBalance(Wallet wallet) =>
      AppMoneyFormat.currency(wallet.balance, wallet.currency);

  /// Màn hình đầy đủ thay cho bottomsheet trước đây.
  void _openWalletOverview(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WalletOverviewPage(homeCubit: homeCubit)),
    );
  }

  void _showBalanceHelp(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.totalBalance),
        content: Text(l10n.totalBalanceHelpText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}