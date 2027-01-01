import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../../wallet/domain/requests/update_wallet_request.dart';
import '../../../wallet/domain/services/wallet_categories.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../domain/entities/category.dart';
import '../widgets/category_switch_card.dart';

/// Danh mục này dùng ở những ví nào.
class CategoryWalletsPage extends StatefulWidget {
  final Category category;

  /// Mọi danh mục, để bật con thì bật cả cha và tắt cha thì tắt cả con.
  final List<Category> categories;

  const CategoryWalletsPage({super.key, required this.category, required this.categories});

  @override
  State<CategoryWalletsPage> createState() => _CategoryWalletsPageState();
}

class _CategoryWalletsPageState extends State<CategoryWalletsPage> {
  late final WalletCubit _cubit = sl<WalletCubit>()..loadWallets();
  String? _error;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _toggle(Wallet wallet, bool isOn) async {
    try {
      await sl<WalletRepository>().updateWallet(
        wallet.id,
        UpdateWalletRequest(
          hiddenCategoryIds: CategoryVisibility.toggle(
            wallet.hiddenCategoryIds,
            widget.categories,
            widget.category,
            isOn: isOn,
          ),
        ),
      );
      if (mounted) setState(() => _error = null);
      await _cubit.loadWallets();
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(title: Text(widget.category.label)),
      body: BlocBuilder<WalletCubit, WalletState>(
        bloc: _cubit,
        builder: (context, state) => switch (state) {
          WalletLoaded(:final wallets) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                if (_error case final error?) ...[
                  FormErrorBox(error),
                  const SizedBox(height: 12),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                  child: Text(
                    wallets.isEmpty ? l10n.noWalletsYet : l10n.categoryWalletsHelp,
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ),
                if (wallets.isNotEmpty)
                  SwitchCard(
                    label: l10n.categoryWallets,
                    rows: [
                      for (final wallet in wallets)
                        SwitchRow(
                          leading: Icon(
                            walletTypeIcon(wallet.walletType),
                            color: parseCategoryColor(wallet.color),
                          ),
                          title: wallet.name,
                          value: !wallet.hiddenCategoryIds.contains(widget.category.id),
                          onChanged: (isOn) => _toggle(wallet, isOn),
                        ),
                    ],
                  ),
              ],
            ),
          WalletError(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  TextButton(onPressed: _cubit.loadWallets, child: Text(l10n.retry)),
                ],
              ),
            ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
