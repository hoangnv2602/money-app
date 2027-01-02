import 'package:flutter/material.dart';

import '../../features/wallet/domain/entities/wallet.dart';
import '../utils/category_icon_set.dart';
import '../utils/category_icons.dart';
import 'category_glyph.dart';

/// Hình của một tính năng, cùng bộ với hình danh mục: đứng đầu dòng trong form, menu, bảng chọn.
/// Nút bấm (mũi tên, dấu cộng, xoá) và menu ba chấm thì vẫn dùng [Icon] nét đơn.
class AppIconTile extends StatelessWidget {
  final AppIcon icon;

  /// Màu nền. Null = màu của chính hình.
  final Color? color;
  final double size;

  const AppIconTile(this.icon, {super.key, this.color, this.size = 40});

  @override
  Widget build(BuildContext context) => CategoryIconTile(icon.art, color: color, size: size);
}

AppIcon walletTypeIcon(int walletType) => switch (walletType) {
      2 => AppIcon.bank,
      3 => AppIcon.eWallet,
      4 => AppIcon.savings,
      5 => AppIcon.creditCard,
      _ => AppIcon.cash,
    };

/// Hình theo loại ví, nền theo màu người dùng chọn cho ví.
class WalletIconTile extends StatelessWidget {
  final Wallet wallet;
  final double size;

  const WalletIconTile(this.wallet, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) => AppIconTile(
        walletTypeIcon(wallet.walletType),
        color: parseCategoryColor(wallet.color),
        size: size,
      );
}
