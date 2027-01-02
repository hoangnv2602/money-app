import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/push/push_notification_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notification_cubit.dart';

/// Mọi thông báo app đã gửi. Mở ra là coi như đã đọc hết.
class NotificationListPage extends StatefulWidget {
  const NotificationListPage({super.key});

  @override
  State<NotificationListPage> createState() => _NotificationListPageState();
}

class _NotificationListPageState extends State<NotificationListPage> {
  final _cubit = sl<NotificationCubit>();

  /// Thông báo còn mới lúc mở màn: đã báo server là đọc rồi nhưng vẫn phải chỉ ra cái nào mới.
  final _fresh = <String>{};

  @override
  void initState() {
    super.initState();
    _takeFresh(_cubit.state);
    _cubit.load();
  }

  void _takeFresh(NotificationState state) {
    if (state.unreadCount == 0) return;
    _fresh.addAll(state.items!.where((n) => !n.isRead).map((n) => n.id));
    _cubit.markAllRead();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: BlocConsumer<NotificationCubit, NotificationState>(
        bloc: _cubit,
        listener: (_, state) => _takeFresh(state),
        builder: (context, state) {
          final items = state.items;
          if (items == null) {
            return state.failed
                ? LoadError(title: l10n.couldNotLoadNotifications, onRetry: _cubit.load)
                : const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: _cubit.load,
            child: items.isEmpty
                ? EmptyStateFill(
                    child: EmptyState(
                      icon: AppIcon.bell,
                      title: l10n.noNotificationsYet,
                      message: l10n.notificationsExplanation,
                    ),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (_, index) => _buildItem(l10n, items[index]),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildItem(AppLocalizations l10n, AppNotification item) {
    final isFresh = _fresh.contains(item.id);
    final time = item.createdAt.toLocal();
    final route = PushNotificationService.routeOf({'type': item.type, 'relatedId': item.relatedId});

    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: route == null ? null : () => context.push(route),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconTile(_iconOf(item.type), size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isFresh ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (item.body.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(item.body, style: const TextStyle(fontSize: 12.5)),
                ],
                const SizedBox(height: 2),
                Text(
                  '${DateFormat.Hm().format(time)} · ${AppDateFormat.date(time)}',
                  style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          if (isFresh)
            Semantics(
              label: l10n.unreadLabel,
              child: Container(
                width: 8,
                height: 8,
                margin: const EdgeInsetsDirectional.only(start: 8, top: 6),
                decoration: BoxDecoration(color: AppTheme.primaryColor, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }

  static AppIcon _iconOf(String type) => switch (type) {
        'recurring_rule' => AppIcon.recurring,
        'bill' => AppIcon.bill,
        'budget' => AppIcon.budget,
        'credit_due' => AppIcon.creditCard,
        'wallet_invitation' => AppIcon.invite,
        'shared_wallet' => AppIcon.people,
        'own_activity' => AppIcon.phone,
        _ => AppIcon.bell,
      };
}
