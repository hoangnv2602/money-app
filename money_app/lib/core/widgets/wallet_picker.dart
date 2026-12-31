import 'package:flutter/material.dart';

import '../../features/wallet/domain/entities/wallet.dart';
import '../theme/app_theme.dart';
import '../utils/app_money_format.dart';
import '../utils/category_icons.dart';
import '../../l10n/app_localizations.dart';

/// Icon đại diện cho từng loại ví. Dùng chung cho mọi nơi liệt kê ví trong một bảng
/// chọn — trước đây `add_transaction_page`, `transfer_page` và
/// `recurring_transaction_form_page` mỗi nơi tự chép lại đúng bốn dòng switch này.
IconData walletTypeIcon(int walletType) => switch (walletType) {
  2 => Icons.account_balance,
  3 => Icons.account_balance_wallet,
  4 => Icons.savings_outlined,
  5 => Icons.credit_card,
  _ => Icons.payments_outlined,
};

/// Số dư, kèm tên chủ khi là ví người khác chia sẻ — hai người rất dễ cùng có ví "Tiền mặt".
String walletSubtitle(AppLocalizations l10n, Wallet wallet) => [
  AppMoneyFormat.currency(wallet.balance, wallet.currency),
  if (wallet.isShared) l10n.walletOfOwner(wallet.ownerName ?? ''),
].join(' • ');

/// Bảng chọn ví dùng chung, mở dưới dạng bottom sheet.
///
/// Trước đây ba form (thêm giao dịch, chuyển tiền, giao dịch định kỳ) mỗi nơi tự vẽ lại
/// bảng này với tên hàm khác nhau và hành vi lệch nhau đôi chỗ (ví dụ `add_transaction_page`
/// từng gắn cứng "đ" cho mọi loại tiền tệ). Gom về một chỗ giống cách đã làm với
/// `CategoryPickerPage`.
///
/// Trả về [Wallet] đã chọn, hoặc null nếu người dùng đóng sheet mà không chọn.
Future<Wallet?> showWalletPicker({
  required BuildContext context,
  required List<Wallet> wallets,
  Wallet? selected,
  String? title,
}) {
  return showModalBottomSheet<Wallet>(
    context: context,
    // Không giới hạn theo tỉ lệ mặc định (9/16 màn hình): người dùng có thể có nhiều
    // hơn một trang ví, danh sách phải tự cuộn thay vì tràn ra ngoài sheet.
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) =>
        _WalletPickerSheet(wallets: wallets, selected: selected, title: title),
  );
}

class _WalletPickerSheet extends StatelessWidget {
  final List<Wallet> wallets;
  final Wallet? selected;
  final String? title;

  const _WalletPickerSheet({
    required this.wallets,
    required this.selected,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // DraggableScrollableSheet thay vì tự tính chiều cao bằng Column/ConstrainedBox:
    // cách tự tính từng bị tràn khi danh sách dài (7+ ví) — widget này được viết riêng
    // để một cử chỉ vừa kéo giãn sheet vừa cuộn nội dung mà không xung đột.
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title ?? l10n.chooseWallet,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                if (wallets.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.noWalletsYetCreateOne,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                else
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        for (final wallet in wallets)
                          _buildTile(context, wallet),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTile(BuildContext context, Wallet wallet) {
    final color = parseCategoryColor(wallet.color);
    final isSelected = wallet.id == selected?.id;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(walletTypeIcon(wallet.walletType), color: color, size: 22),
      ),
      title: Text(
        wallet.name,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      subtitle: Text(
        walletSubtitle(AppLocalizations.of(context)!, wallet),
        style: TextStyle(
          color: wallet.balance < 0 ? Colors.red : AppTheme.textSecondary,
          fontSize: 13,
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.check_circle,
              color: AppTheme.primaryColor,
              size: 22,
            )
          : null,
      onTap: () => Navigator.pop(context, wallet),
    );
  }
}
