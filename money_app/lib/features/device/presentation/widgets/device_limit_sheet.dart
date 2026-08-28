import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/customer_device.dart';
import 'device_tile.dart';
import '../../../../l10n/app_localizations.dart';

/// Hỏi người dùng muốn đăng xuất thiết bị nào để nhường chỗ đăng nhập.
///
/// Trả về id thiết bị được chọn, hoặc null nếu người dùng đóng lại.
Future<String?> showDeviceLimitSheet(
  BuildContext context, {
  required String message,
  required int maxDevices,
  required List<CustomerDevice> devices,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext)!;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.devices, color: AppTheme.warningColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.deviceLimitReachedTitle(maxDevices),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.chooseDeviceToLogoutHint,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              // Cuộn được: gói nhiều thiết bị thì danh sách dài hơn màn hình.
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: devices.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final device = devices[index];
                    return DeviceTile(
                      device: device,
                      trailing: const Icon(
                        Icons.logout,
                        size: 18,
                        color: AppTheme.errorColor,
                      ),
                      onTap: () => Navigator.of(sheetContext).pop(device.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(l10n.later),
              ),
            ],
          ),
        ),
      );
    },
  );
}
