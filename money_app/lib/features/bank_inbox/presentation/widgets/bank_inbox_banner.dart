import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/bank_inbox_cubit.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Nhắc còn khoản ngân hàng báo mà chưa ghi vào sổ: chưa xác nhận thì số dư trong app chưa đổi.
class BankInboxBanner extends StatelessWidget {
  final VoidCallback onOpen;

  const BankInboxBanner({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) => BlocBuilder<BankInboxCubit, BankInboxState>(
        bloc: sl<BankInboxCubit>(),
        builder: (context, state) {
          if (state.items.isEmpty) return const SizedBox.shrink();
          final l10n = AppLocalizations.of(context)!;

          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Material(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const AppIconTile(AppIcon.bank, size: 36),
                title: Text(
                  l10n.bankItemsWaiting(state.items.length),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                onTap: onOpen,
              ),
            ),
          );
        },
      );
}
