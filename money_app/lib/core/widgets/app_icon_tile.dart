import 'package:flutter/material.dart';

import '../../features/wallet/domain/entities/wallet.dart';
import '../utils/category_icon_set.dart';
import '../utils/category_icons.dart';
import '../utils/category_look.dart';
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

/// Hình và màu nền để hiện ví. Chưa chọn hình thì đoán theo tên ("Mua xe" ra xe), không đoán được thì theo loại ví.
///
/// Chỉ đoán cho tiền mặt và tiết kiệm: thẻ, ngân hàng và ví điện tử thì loại ví mới là thứ cần nhận ra.
(String icon, String color) walletLook({
  required String name,
  required int walletType,
  required String? icon,
  required String color,
}) {
  if (icon != null && icon.isNotEmpty) return (icon, categoryIconColor(icon));

  final guess = walletType == 1 || walletType == 4 ? CategoryLook.guess(name) : null;
  return guess == null ? (walletTypeIcon(walletType).art, color) : (guess, categoryIconColor(guess));
}

class WalletIconTile extends StatelessWidget {
  final Wallet wallet;
  final double size;

  const WalletIconTile(this.wallet, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = walletLook(
      name: wallet.name,
      walletType: wallet.walletType,
      icon: wallet.icon,
      color: wallet.color,
    );
    return CategoryIconTile(icon, color: parseCategoryColor(color), size: size);
  }
}
