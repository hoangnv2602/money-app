import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Màn trống: icon, tên trạng thái, một câu gợi ý nên làm gì.
///
/// Màn có nút nổi "Thêm..." thì đừng truyền [action]: hai nút cùng việc trên một màn là thừa.
class EmptyState extends StatelessWidget {
  final IconData icon;
  /// Null khi chỉ có một câu giải thích, không có tên trạng thái riêng.
  final String? title;
  final String? message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    this.title,
    this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      // Màn thấp (bàn phím đang mở, chữ phóng to) thì cuộn chứ không tràn.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
              ),
              child: Icon(icon, size: 32, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 16),
            if (title case final title?)
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            if (message case final message?) ...[
              if (title != null) const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textSecondary),
              ),
            ],
            if (action case final action?) ...[const SizedBox(height: 20), action],
          ],
        ),
      ),
    );
  }
}

/// [EmptyState] nằm giữa phần màn hình còn trống bên dưới [header], và vẫn kéo để làm mới được.
class EmptyStateFill extends StatelessWidget {
  final EmptyState child;
  final Widget? header;

  const EmptyStateFill({super.key, required this.child, this.header});

  @override
  Widget build(BuildContext context) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (header case final header?)
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(child: header),
            ),
          SliverFillRemaining(hasScrollBody: false, child: child),
        ],
      );
}

/// Không tải được dữ liệu: luôn kèm nút thử lại.
class LoadError extends StatelessWidget {
  final String title;
  final String? message;
  final VoidCallback onRetry;

  const LoadError({super.key, required this.title, this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => EmptyState(
        icon: Icons.cloud_off,
        title: title,
        message: message,
        action: OutlinedButton(
          onPressed: onRetry,
          child: Text(AppLocalizations.of(context)!.retry),
        ),
      );
}
