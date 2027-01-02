import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../routes/routes.dart';
import '../theme/app_theme.dart';

/// Gói đang dùng không cho làm việc này. Không phải lỗi nên không tô đỏ, và luôn có lối sang màn gói:
/// báo "cần Premium" rồi để đó thì người dùng không biết đi đâu tiếp.
class PlanLimitBox extends StatelessWidget {
  final String message;
  final EdgeInsetsGeometry margin;

  const PlanLimitBox(this.message, {super.key, this.margin = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textPrimary)),
          const SizedBox(height: 4),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => context.push(Routes.subscriptions),
            child: Text(AppLocalizations.of(context)!.viewPlans),
          ),
        ],
      ),
    );
  }
}
