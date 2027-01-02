import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/status_view.dart';
import '../../domain/entities/customer_device.dart';
import '../cubit/device_cubit.dart';
import '../widgets/device_tile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/category_icon_set.dart';

/// Thiết bị đang đăng nhập vào tài khoản, và số thiết bị gói cho phép.
class DeviceListPage extends StatelessWidget {
  const DeviceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DeviceCubit>()..loadDevices(),
      child: const _DeviceListContent(),
    );
  }
}

class _DeviceListContent extends StatelessWidget {
  const _DeviceListContent();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.loggedInDevices),
      ),
      body: BlocBuilder<DeviceCubit, DeviceState>(
        builder: (context, state) {
          if (state is DeviceLoading || state is DeviceInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DeviceError) {
            return LoadError(
              title: state.message,
              onRetry: () => context.read<DeviceCubit>().loadDevices(),
            );
          }

          final loaded = state as DeviceLoaded;

          return RefreshIndicator(
            onRefresh: () => context.read<DeviceCubit>().loadDevices(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _QuotaCard(used: loaded.devices.devices.length, max: loaded.devices.maxDevices),
                const SizedBox(height: 12),
                if (loaded.devices.devices.isEmpty)
                  EmptyState(
                    icon: AppIcon.computer,
                    title: l10n.noDevicesRecordedYet,
                    message: l10n.pullToReloadHint,
                  )
                else
                  Container(
                    decoration: AppTheme.cardDecoration,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Column(
                      children: [
                        for (final device in loaded.devices.devices)
                          DeviceTile(
                            device: device,
                            trailing: device.isCurrentDevice
                                ? null
                                : IconButton(
                                    icon: Icon(Icons.logout,
                                        size: 20, color: AppTheme.errorColor),
                                    tooltip: l10n.logoutDeviceTooltip,
                                    onPressed: () => _confirmRevoke(context, device),
                                  ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const _ExplainerCard(),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmRevoke(BuildContext context, CustomerDevice device) async {
    final cubit = context.read<DeviceCubit>();
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.logoutDeviceTitle),
        content: Text(l10n.logoutDeviceConfirmMessage(device.displayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.logout, style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await cubit.revokeDevice(device.id);
      AppLog.info('Đã đăng xuất ${device.displayName}');
    } catch (e) {
      AppLog.error('Không đăng xuất được: ${AppException.from(e).message}');
    }
  }
}

class _QuotaCard extends StatelessWidget {
  final int used;
  final int max;

  const _QuotaCard({required this.used, required this.max});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isFull = max > 0 && used >= max;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Icon(
            isFull ? Icons.error_outline : Icons.check_circle_outline,
            color: isFull ? AppTheme.warningColor : AppTheme.successColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.deviceQuotaUsage(used, max),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isFull ? l10n.deviceQuotaFullMessage : l10n.deviceQuotaDependsOnPlan,
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hạn mức thiết bị dễ hiểu nhầm, nên nói rõ ngay trên màn hình thay vì để người dùng đoán.
class _ExplainerCard extends StatelessWidget {
  const _ExplainerCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.deviceCalculationTitle,
            style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.deviceCalculationExplanation,
            style: TextStyle(color: AppTheme.textSecondary, height: 1.4, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

