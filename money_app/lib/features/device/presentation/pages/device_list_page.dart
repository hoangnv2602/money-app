import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/entities/customer_device.dart';
import '../cubit/device_cubit.dart';
import '../widgets/device_tile.dart';
import '../../../../l10n/app_localizations.dart';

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
        backgroundColor: AppTheme.cardColor,
      ),
      body: BlocBuilder<DeviceCubit, DeviceState>(
        builder: (context, state) {
          if (state is DeviceLoading || state is DeviceInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DeviceError) {
            return _ErrorView(
              message: state.message,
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
                  const _EmptyView()
                else
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Column(
                      children: [
                        for (final device in loaded.devices.devices)
                          DeviceTile(
                            device: device,
                            trailing: device.isCurrentDevice
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.logout,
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
            child: Text(l10n.logout, style: const TextStyle(color: AppTheme.errorColor)),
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
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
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
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isFull ? l10n.deviceQuotaFullMessage : l10n.deviceQuotaDependsOnPlan,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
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
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.deviceCalculationExplanation,
            style: const TextStyle(color: AppTheme.textSecondary, height: 1.4, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(Icons.devices_other, size: 56, color: AppTheme.textSecondary),
          const SizedBox(height: 12),
          Text(
            l10n.noDevicesRecordedYet,
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.pullToReloadHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: AppTheme.textSecondary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.retry),
            ),
          ],
        ),
      ),
    );
  }
}
