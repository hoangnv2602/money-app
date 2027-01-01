import 'package:flutter/material.dart';

import '../../../../core/plan/plan_limits.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/filter_chip_bar.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_save_bar.dart';
import '../../../../core/widgets/sheet_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/category_group.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/requests/create_category_request.dart';
import '../../domain/requests/update_category_request.dart';
import '../widgets/category_avatar.dart';
import '../../../../core/locale/system_names.dart';

/// Tạo hoặc sửa một danh mục của riêng người dùng. Trả về [Category] vừa lưu.
///
/// Chỉ cho tạo khoản chi và khoản thu. Danh mục vay/nợ quyết định tiền vào hay ra khỏi
/// ví, tự đặt thêm rất dễ chọn nhầm chiều và làm sai số dư.
class CategoryFormPage extends StatefulWidget {
  final Category? existing;

  /// 1 = khoản thu, 2 = khoản chi.
  final int initialType;

  /// True khi nơi gọi chỉ dùng được đúng [initialType].
  final bool lockType;

  const CategoryFormPage({
    super.key,
    this.existing,
    this.initialType = 2,
    this.lockType = false,
  });

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  static const _colors = [
    '#EF4444', '#F97316', '#F59E0B', '#22C55E', '#14B8A6', '#06B6D4', //
    '#2563EB', '#6366F1', '#8B5CF6', '#EC4899', '#A16207', '#64748B',
  ];

  late final _nameController = TextEditingController(text: widget.existing?.name);
  late int _type = widget.existing?.type ?? widget.initialType;
  late String _icon = widget.existing?.icon ?? pickableCategoryIcons.first;
  late String _color = widget.existing?.color ?? _colors.first;

  List<CategoryGroup> _groups = const [];
  CategoryGroup? _group;

  List<Category> _categories = const [];
  Category? _parent;

  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.existing != null;

  List<CategoryGroup> get _groupsOfType =>
      _groups.where((g) => g.types.contains(_type)).toList();

  /// Danh mục nhận được danh mục này làm con. Chỉ hai cấp, nên danh mục đang có con thì
  /// không chuyển vào trong danh mục khác được.
  List<Category> get _parentOptions {
    final existing = widget.existing;
    if (existing != null && _categories.any((c) => c.parentCategoryId == existing.id)) {
      return const [];
    }

    return [
      for (final c in _categories)
        if (c.type == _type &&
            c.isParent &&
            c.id != existing?.id &&
            (c.isActive || c.id == _parent?.id) &&
            // Con phải cùng nhóm với cha, mà nhóm thì không đổi được sau khi tạo.
            (existing == null
                ? _groupsOfType.any((g) => g.name == c.groupName)
                : c.groupName == existing.groupName))
          c,
    ];
  }

  late PlanLimits _limits = sl<PlanLimitsStore>().current;

  /// Danh mục cũ vẫn sửa được, gói miễn phí chỉ không tạo thêm được danh mục chi.
  bool get _needsPremium => !_isEditing && _type == 2 && !_limits.canCreateExpenseCategory;

  bool get _canSave =>
      !_needsPremium && _nameController.text.trim().isNotEmpty && (_isEditing || _group != null);

  @override
  void initState() {
    super.initState();
    if (!_isEditing) {
      _loadGroups();
      _loadLimits();
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories.mine;
        _parent = _categories
            .where((c) => c.id == widget.existing?.parentCategoryId)
            .firstOrNull;
      });
    } catch (e) {
      // Danh mục cha là phần tuỳ chọn, thiếu nó vẫn tạo được danh mục.
      AppLog.error('Không tải được danh mục cha: ${AppException.from(e).message}');
    }
  }

  Future<void> _loadLimits() async {
    final limits = await sl<PlanLimitsStore>().refresh();
    if (mounted) setState(() => _limits = limits);
  }

  Future<void> _loadGroups() async {
    try {
      final groups = await sl<CategoryRepository>().getCategoryGroups();
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _error = null;
        _selectOnlyGroup();
      });
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    }
  }

  void _selectOnlyGroup() {
    final options = _groupsOfType;
    _group = options.length == 1 ? options.single : null;
    _parent = null;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    final repository = sl<CategoryRepository>();
    final name = _nameController.text.trim();

    try {
      final existing = widget.existing;
      final saved = existing != null
          ? await repository.updateCategory(
              existing.id,
              UpdateCategoryRequest(
                name: name,
                icon: _icon,
                color: _color,
                parentCategoryId: _changedParentId(existing),
              ),
            )
          : await repository.createCategory(
              CreateCategoryRequest(
                name: name,
                icon: _icon,
                color: _color,
                categoryGroupId: _group!.id,
                parentCategoryId: _parent?.id,
                transactionType: _type,
              ),
            );
      if (mounted) Navigator.pop(context, saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppException.from(e).message;
      });
    }
  }

  String? _changedParentId(Category existing) {
    // Danh sách chưa tải được thì không biết cha cũ là ai, đừng gỡ nhầm.
    if (_categories.isEmpty || _parent?.id == existing.parentCategoryId) return null;
    return _parent?.id ?? UpdateCategoryRequest.noParent;
  }

  Future<void> _pickParent() async {
    final l10n = AppLocalizations.of(context)!;
    final options = _parentOptions;

    final picked = await showModalBottomSheet<({Category? parent})>(
      context: context,
      backgroundColor: AppTheme.cardColor,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              SheetHeader(l10n.parentCategoryLabel),
              for (final option in [null, ...options])
                ListTile(
                  leading: option == null
                      ? Icon(Icons.block, size: 36, color: AppTheme.textSecondary)
                      : CategoryAvatar(category: option, size: 36),
                  title: Text(option?.name ?? l10n.noParentCategory),
                  trailing: option?.id == _parent?.id
                      ? Icon(Icons.check, color: AppTheme.primaryColor)
                      : null,
                  onTap: () => Navigator.pop(ctx, (parent: option)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;

    setState(() {
      _parent = picked.parent;
      if (_parent case final parent? when !_isEditing) {
        _group = _groupsOfType.firstWhere((g) => g.name == parent.groupName);
      }
    });
  }

  Future<void> _pickGroup() async {
    // Lần tải lúc mở form có thể hỏng vì mất mạng; chạm vào ô là thử lại.
    if (_groups.isEmpty) await _loadGroups();
    if (!mounted || _groupsOfType.isEmpty) return;

    final picked = await showModalBottomSheet<CategoryGroup>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              SheetHeader(AppLocalizations.of(ctx)!.chooseCategoryGroup),
              for (final group in _groupsOfType)
                ListTile(
                  title: Text(systemName(group.name)),
                  trailing: group == _group
                      ? Icon(Icons.check, color: AppTheme.primaryColor)
                      : null,
                  onTap: () => Navigator.pop(ctx, group),
                ),
            ],
          ),
        ),
      ),
    );

    if (picked == null) return;
    setState(() {
      _group = picked;
      if (_parent?.groupName != picked.name) _parent = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? l10n.editCategory : l10n.addCategory)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!_isEditing && !widget.lockType) ...[
            FilterChipBar<int>(
              options: [(2, l10n.tabExpense), (1, l10n.tabIncome)],
              selected: _type,
              padding: EdgeInsets.zero,
              onSelected: (type) => setState(() {
                _type = type;
                _selectOnlyGroup();
              }),
            ),
            const SizedBox(height: 16),
          ],
          if (_needsPremium) ...[
            FormErrorBox(l10n.freePlanCategoryLimit),
            const SizedBox(height: 16),
          ],
          FormCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    _buildIconTile(_icon, isSelected: false),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        autofocus: !_isEditing,
                        maxLength: 100,
                        onChanged: (_) => setState(() => _error = null),
                        style: TextStyle(fontSize: 16, color: AppTheme.textPrimary),
                        decoration: InputDecoration(
                          hintText: l10n.categoryNameHint,
                          hintStyle: TextStyle(color: AppTheme.textSecondary),
                          counterText: '',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!_isEditing) ...[
                const FormDivider(),
                FormFieldRow(
                  icon: Icons.folder_outlined,
                  label: l10n.categoryGroupLabel,
                  value: _group?.name ?? l10n.chooseCategoryGroup,
                  valueColor: _group == null ? AppTheme.textSecondary : null,
                  onTap: _pickGroup,
                ),
              ],
              if (_parentOptions.isNotEmpty) ...[
                const FormDivider(),
                FormFieldRow(
                  icon: Icons.account_tree_outlined,
                  label: l10n.parentCategoryLabel,
                  value: _parent?.name ?? l10n.noParentCategory,
                  valueColor: _parent == null ? AppTheme.textSecondary : null,
                  onTap: _pickParent,
                ),
              ],
            ],
          ),
          if (_error != null) FormErrorBox(_error!),
          _buildLabel(l10n.colorLabel),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [for (final color in _colors) _buildColorDot(color)],
          ),
          _buildLabel(l10n.iconLabel),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final icon in pickableCategoryIcons)
                InkWell(
                  onTap: () => setState(() => _icon = icon),
                  borderRadius: BorderRadius.circular(10),
                  child: _buildIconTile(icon, isSelected: icon == _icon),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: FormSaveBar(
        label: l10n.save,
        saving: _saving,
        onPressed: _canSave ? _save : null,
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      );

  Widget _buildColorDot(String hex) {
    final isSelected = hex.toUpperCase() == _color.toUpperCase();

    return InkWell(
      onTap: () => setState(() => _color = hex),
      customBorder: const CircleBorder(),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: parseCategoryColor(hex), shape: BoxShape.circle),
        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
      ),
    );
  }

  Widget _buildIconTile(String icon, {required bool isSelected}) {
    final color = parseCategoryColor(_color);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
      ),
      child: Icon(categoryIcon(icon), color: color, size: 20),
    );
  }
}
