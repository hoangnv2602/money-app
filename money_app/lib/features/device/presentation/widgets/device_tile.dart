import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/customer_device.dart';
import '../../../../l10n/app_localizations.dart';

/// Dùng chung cho hộp thoại lúc đăng nhập và màn quản lý thiết bị, để hai chỗ không mô
/// tả cùng một thiết bị theo hai cách khác nhau.
class DeviceTile extends StatelessWidget {
  final CustomerDevice device;
  final Widget? trailing;
  final VoidCallback? onTap;

  const DeviceTile({super.key, required this.device, this.trailing, this.onTap});

  static IconData iconFor(String? platform) => switch (platform) {
        'android' => Icons.phone_android,
        'ios' => Icons.phone_iphone,
        'web' => Icons.language,
        'macos' || 'windows' || 'linux' => Icons.laptop_mac,
        _ => Icons.devices_other,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(iconFor(device.platform), color: AppTheme.primaryColor),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              device.displayName,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (device.isCurrentDevice) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.successColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                l10n.currentDeviceBadge,
                style: const TextStyle(fontSize: 11, color: AppTheme.successColor),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        l10n.lastActive(device.lastSeenLabel),
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
      ),
      trailing: trailing,
    );
  }
}
