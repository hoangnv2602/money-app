import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/option_menu.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../budget/domain/repositories/budget_repository.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../domain/entities/category.dart';
import '../../domain/services/category_merge.dart';
import '../cubit/category_cubit.dart';
import 'category_form_page.dart';
import 'category_picker_page.dart';
import 'category_wallets_page.dart';
import '../../../../core/locale/system_names.dart';

enum _CategoryAction { edit, wallets, merge, toggleActive, delete }

/// Danh mục của người dùng: thêm, sửa, gộp, ẩn, xoá. Danh mục có sẵn chỉ chọn được ví dùng nó.
class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  late final CategoryCubit _cubit;
  int _type = 2;

  @override
  void initState() {
    super.initState();
    _cubit = sl<CategoryCubit>()..loadCategories();
    // Hiện ngay bản trong máy rồi mới hỏi server: danh mục có thể vừa đổi ở máy khác.
    _cubit.loadCategories(forceRefresh: true);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openForm([Category? existing]) async {
    final saved = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryFormPage(existing: existing, initialType: _type),
      ),
    );
    if (saved == null || !mounted) return;

    // Tạo khoản thu trong khi đang xem khoản chi thì phải nhảy sang, không là tưởng mất.
    setState(() => _type = saved.type);
    _cubit.loadCategories();
  }

  Future<void> _onAction(Category category, _CategoryAction action) async {
    switch (action) {
      case _CategoryAction.edit:
        await _openForm(category);
      case _CategoryAction.wallets:
        await _openWallets(category);
      case _CategoryAction.merge:
        await _merge(category);
      case _CategoryAction.toggleActive:
        await _setActive(category, !category.isActive);
      case _CategoryAction.delete:
        await _delete(category);
    }
  }

  List<Category> get _all => switch (_cubit.state) {
        CategoryLoaded(:final categories) => categories,
        _ => const [],
      };

  Future<void> _openWallets(Category category) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CategoryWalletsPage(category: category, categories: _all),
        ),
      );

  Future<void> _merge(Category source) async {
    final l10n = AppLocalizations.of(context)!;
    final all = _all;
    final targets = CategoryMerge.targetsFor(source, all);
    if (targets.isEmpty) return _showProblem(l10n.noMergeTarget);

    final target = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: targets,
          initialTab: source.type == 1 ? 1 : 0,
          showTypeTabs: false,
          allowCreate: false,
        ),
      ),
    );
    if (target == null || !mounted) return;

    try {
      final merge = CategoryMerge.preview(
        source: source,
        target: target,
        categories: all,
        transactions: await sl<TransactionRepository>().getTransactions(pageSize: 1000000),
        budgets: await sl<BudgetRepository>().getBudgets(),
      );
      if (!mounted || !await _confirmMerge(source, target, merge)) return;

      await _cubit.mergeCategory(source.id, target.id);
      AppLog.info('Đã gộp ${source.name} vào ${target.name}.');
    } catch (e) {
      await _showProblem(AppException.from(e).message);
    }
  }

  Future<bool> _confirmMerge(Category source, Category target, CategoryMerge merge) async {
    final l10n = AppLocalizations.of(context)!;
    final name = target.label;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.mergeCategoryTitle(source.label, name)),
        content: Text([
          l10n.mergeMovesTransactions(merge.transactions, name),
          if (merge.children > 0) l10n.mergeMovesChildren(merge.children, name),
          if (merge.budgetsMoved > 0) l10n.mergeMovesBudgets(merge.budgetsMoved, name),
          if (merge.budgetsDropped > 0) l10n.mergeDropsBudgets(merge.budgetsDropped, name),
          l10n.mergeFinalNote(source.label),
        ].join('\n\n')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.mergeAction, style: const TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _setActive(Category category, bool isActive) async {
    try {
      await _cubit.setActive(category.id, isActive);
    } catch (e) {
      await _showProblem(AppException.from(e).message);
    }
  }

  Future<void> _delete(Category category) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteCategoryTitle(category.label)),
        content: Text(l10n.deleteCategoryMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _cubit.deleteCategory(category.id);
      AppLog.info('Đã xoá danh mục ${category.name}.');
    } catch (e) {
      final failure = AppException.from(e);
      // Server từ chối vì còn giao dịch dùng tới: ẩn đi là việc người dùng thật sự muốn.
      final canHide = failure.code == 'INVALID_OPERATION' && category.isActive;
      await _showProblem(failure.message, onHide: canHide ? () => _setActive(category, false) : null);
    }
  }

  Future<void> _showProblem(String message, {Future<void> Function()? onHide}) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;

    final hide = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.close)),
          if (onHide != null)
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.hideCategory)),
        ],
      ),
    );
    if (hide == true) await onHide?.call();
  }

  String _typeLabel(AppLocalizations l10n, int type) =>
      type == 1 ? l10n.tabIncome : l10n.tabExpense;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        // Loại đang xem chọn trong nút ba chấm, nên phải ghi ra ở đây.
        title: Column(
          children: [
            Text(l10n.category),
            Text(
              _typeLabel(l10n, _type),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.addCategory,
            onPressed: _openForm,
          ),
          OptionMenuButton(
            options: () => [
              MenuOption.choices(
                icon: Icons.filter_list,
                label: l10n.categoryTypeLabel,
                choices: [
                  for (final type in const [2, 1])
                    MenuChoice(
                      label: _typeLabel(l10n, type),
                      selected: type == _type,
                      onTap: () => setState(() => _type = type),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: BlocBuilder<CategoryCubit, CategoryState>(
              bloc: _cubit,
              builder: (context, state) => switch (state) {
                CategoryLoaded(:final categories) => _buildList(l10n, categories),
                CategoryError(:final message) => _buildError(l10n, message),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(AppLocalizations l10n, String message) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => _cubit.loadCategories(forceRefresh: true),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );

  Widget _buildList(AppLocalizations l10n, List<Category> all) {
    final ofType = all.where((c) => c.type == _type).toList();
    final mine = ofType.where((c) => !c.isSystem).toList();
    final system = ofType.where((c) => c.isSystem && c.isActive).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _buildLabel(l10n.myCategoriesSection),
        if (mine.isEmpty)
          _buildCard([
            ListTile(
              leading: Icon(Icons.add_circle_outline, color: AppTheme.primaryColor),
              title: Text(
                l10n.noCustomCategories,
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
              ),
              onTap: _openForm,
            ),
          ])
        else
          _buildCard([for (final c in mine) _buildRow(l10n, c)]),
        const SizedBox(height: 16),
        _buildLabel(l10n.systemCategoriesSection),
        _buildCard([for (final c in system) _buildRow(l10n, c)]),
      ],
    );
  }

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      );

  Widget _buildCard(List<Widget> rows) => Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) Divider(height: 1, indent: 64, color: AppTheme.subtleColor),
              row,
            ],
          ],
        ),
      );

  Widget _buildRow(AppLocalizations l10n, Category category) {
    final color = parseCategoryColor(category.color);

    return Opacity(
      opacity: category.isActive ? 1 : 0.5,
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        onTap: () => category.isSystem ? _openWallets(category) : _openForm(category),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(categoryIcon(category.icon), color: color, size: 18),
        ),
        title: Text(
          category.label,
          style: TextStyle(fontSize: 15, color: AppTheme.textPrimary),
        ),
        subtitle: Text(
          category.isActive
              ? systemName(category.parentCategoryName ?? category.groupName ?? l10n.otherGroup)
              : l10n.categoryHidden,
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        trailing: PopupMenuButton<_CategoryAction>(
          icon: Icon(Icons.more_vert, color: AppTheme.textSecondary),
          onSelected: (action) => _onAction(category, action),
          itemBuilder: (_) => [
            if (!category.isSystem)
              PopupMenuItem(value: _CategoryAction.edit, child: Text(l10n.edit)),
            PopupMenuItem(value: _CategoryAction.wallets, child: Text(l10n.categoryWallets)),
            if (!category.isSystem) ...[
              PopupMenuItem(value: _CategoryAction.merge, child: Text(l10n.mergeCategory)),
              PopupMenuItem(
                value: _CategoryAction.toggleActive,
                child: Text(category.isActive ? l10n.hideCategory : l10n.showCategory),
              ),
              PopupMenuItem(
                value: _CategoryAction.delete,
                child: Text(
                  l10n.delete,
                  style: const TextStyle(color: AppTheme.errorColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
