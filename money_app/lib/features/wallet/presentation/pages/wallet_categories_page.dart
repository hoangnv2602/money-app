import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/option_menu.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../category/presentation/pages/category_form_page.dart';
import '../../../category/presentation/widgets/category_avatar.dart';
import '../../../category/presentation/widgets/category_switch_card.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../domain/requests/update_wallet_request.dart';
import '../../domain/services/wallet_categories.dart';

/// Chọn danh mục dùng ở một ví. Danh mục đã tắt chỉ biến mất khỏi màn chọn, giao dịch cũ và
/// báo cáo giữ nguyên.
class WalletCategoriesPage extends StatefulWidget {
  final Wallet wallet;

  const WalletCategoriesPage({super.key, required this.wallet});

  @override
  State<WalletCategoriesPage> createState() => _WalletCategoriesPageState();
}

class _WalletCategoriesPageState extends State<WalletCategoriesPage> {
  late List<String> _hidden = widget.wallet.hiddenCategoryIds;
  List<Category>? _categories;
  String? _error;

  bool _saving = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (mounted) {
        setState(() => _categories = categories.mine.where((c) => c.isActive).toList());
      }
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    }
  }

  void _apply(List<String> hidden) {
    setState(() => _hidden = hidden);
    _save();
  }

  /// Mỗi lần gửi là cả danh sách, nên gạt nhanh nhiều công tắc thì chỉ cần gửi bản cuối, và
  /// phải lần lượt: hai lượt chạy song song mà về ngược thứ tự là mất lựa chọn sau cùng.
  Future<void> _save() async {
    _dirty = true;
    if (_saving) return;

    _saving = true;
    try {
      while (_dirty) {
        _dirty = false;
        await sl<WalletRepository>()
            .updateWallet(widget.wallet.id, UpdateWalletRequest(hiddenCategoryIds: _hidden));
      }
      if (mounted) setState(() => _error = null);
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    } finally {
      _saving = false;
    }
  }

  /// Danh mục tạo từ đây chỉ dùng ở ví này; tạo ở màn Danh mục thì dùng ở mọi ví.
  Future<void> _create() async {
    final created = await Navigator.push<Category>(
      context,
      MaterialPageRoute(builder: (_) => const CategoryFormPage()),
    );
    if (created == null || !mounted) return;

    try {
      final repository = sl<WalletRepository>();
      final others = (await repository.getWallets())
          .where((w) => !w.isShared && w.id != widget.wallet.id);
      for (final wallet in others) {
        await repository.updateWallet(
          wallet.id,
          UpdateWalletRequest(hiddenCategoryIds: [...wallet.hiddenCategoryIds, created.id]),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
      return;
    }
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories = _categories;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Column(
          children: [
            Text(l10n.walletCategories),
            Text(
              widget.wallet.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.add), tooltip: l10n.addCategory, onPressed: _create),
          if (categories != null)
            OptionMenuButton(
              options: () => [
                MenuOption(
                  icon: Icons.toggle_on_outlined,
                  label: l10n.turnAllOn,
                  onTap: () => _apply(const []),
                ),
                MenuOption(
                  icon: Icons.toggle_off_outlined,
                  label: l10n.turnAllOff,
                  onTap: () => _apply([for (final c in categories) c.id]),
                ),
              ],
            ),
        ],
      ),
      body: categories == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        TextButton(onPressed: _load, child: Text(l10n.retry)),
                      ],
                    ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                if (_error case final error?) ...[
                  FormErrorBox(error),
                  TextButton(onPressed: _save, child: Text(l10n.retry)),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                  child: Text(
                    l10n.walletCategoriesHelp,
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ),
                for (final (label, types) in [
                  (l10n.tabExpense, const [2]),
                  (l10n.tabIncome, const [1]),
                  (l10n.tabDebt, const [3, 6]),
                ])
                  if (_rowsOf(categories, types) case final rows when rows.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: SwitchCard(label: label, rows: rows),
                    ),
              ],
            ),
    );
  }

  List<SwitchRow> _rowsOf(List<Category> all, List<int> types) {
    final ofType = all.where((c) => types.contains(c.type)).toList();
    final ids = {for (final c in ofType) c.id};
    final ordered = [
      for (final parent in ofType)
        if (!ids.contains(parent.parentCategoryId)) ...[
          parent,
          ...ofType.where((c) => c.parentCategoryId == parent.id),
        ],
    ];

    return [
      for (final category in ordered)
        SwitchRow(
          leading: CategoryAvatar(category: category, size: 32),
          title: category.label,
          indented: ids.contains(category.parentCategoryId),
          value: !_hidden.contains(category.id),
          onChanged: (isOn) =>
              _apply(CategoryVisibility.toggle(_hidden, all, category, isOn: isOn)),
        ),
    ];
  }
}
