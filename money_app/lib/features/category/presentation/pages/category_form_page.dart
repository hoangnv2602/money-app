import 'package:flutter/material.dart';

import '../../../../core/plan/plan_limits.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/locale/system_names.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/category_look.dart';
import '../../../../core/widgets/category_glyph.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/form_page.dart';
import '../../../../core/widgets/sheet_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/category_group.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/requests/create_category_request.dart';
import '../../domain/requests/update_category_request.dart';
import '../widgets/category_avatar.dart';
import '../widgets/category_icon_picker.dart';
import '../../../../core/utils/category_icon_set.dart';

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
  static const _defaultIcon = 'star';

  late final _nameController = TextEditingController(text: widget.existing?.name);
  late int _type = widget.existing?.type ?? widget.initialType;
  late String _icon = widget.existing?.icon ?? _defaultIcon;

  /// Chưa tự chọn icon thì icon đoán theo tên đang gõ.
  late bool _iconPicked = _isEditing;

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
      !_needsPremium && _nameController.text.trim().isNotEmpty;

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
        _selectDefaultGroup();
      });
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    }
  }

  /// Không hỏi người dùng nhóm: app không hiện nhóm ở đâu cả, server thì bắt buộc phải có.
  void _selectDefaultGroup() {
    final options = _groupsOfType;
    _group = options.where((g) => g.name == personalGroupName).firstOrNull ?? options.firstOrNull;
    _parent = null;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    // Lần tải lúc mở form có thể hỏng vì mất mạng.
    if (!_isEditing && _group == null) {
      await _loadGroups();
      if (!mounted) return;
      if (_group == null) return setState(() => _saving = false);
    }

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
                color: categoryIconColor(_icon),
                parentCategoryId: _changedParentId(existing),
              ),
            )
          : await repository.createCategory(
              CreateCategoryRequest(
                name: name,
                icon: _icon,
                color: categoryIconColor(_icon),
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

  void _onNameChanged(String name) => setState(() {
        _error = null;
        if (_iconPicked) return;
        final guess = CategoryLook.of(name, null, null).$1;
        _icon = guess == CategoryLook.defaultIcon ? _defaultIcon : guess;
      });

  Future<void> _pickIcon() async {
    FocusScope.of(context).unfocus();
    final picked = await showCategoryIconPicker(context, selected: _icon);
    if (picked == null || !mounted) return;
    setState(() {
      _iconPicked = true;
      _icon = picked;
    });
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

  /// Hình đứng ngay trước tên, bấm vào để đổi.
  Widget _buildIconButton(AppLocalizations l10n) => Tooltip(
        message: l10n.chooseIcon,
        child: Material(
          color: AppTheme.subtleColor,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: _pickIcon,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CategoryIconTile(_icon, size: 44),
                  const SizedBox(width: 2),
                  Icon(Icons.unfold_more, size: 20, color: AppTheme.textSecondary),
                ],
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FormPage(
      title: _isEditing ? l10n.editCategory : l10n.addCategory,
      saving: _saving,
      error: _needsPremium ? l10n.freePlanCategoryLimit : _error,
      onSave: _canSave ? _save : null,
      children: [
        if (!_isEditing && !widget.lockType)
          FormSegments<int>(
            options: [(2, l10n.tabExpense), (1, l10n.tabIncome)],
            selected: _type,
            onSelected: (type) => setState(() {
              _type = type;
              _selectDefaultGroup();
            }),
          ),
        FormCard(children: [
          FormTextField(
            leading: _buildIconButton(l10n),
            hintText: l10n.categoryNameHint,
            controller: _nameController,
            autofocus: !_isEditing,
            maxLength: 100,
            onChanged: _onNameChanged,
          ),
          if (_parentOptions.isNotEmpty) ...[
            const FormDivider(),
            FormFieldRow(
              icon: AppIcon.category,
              label: l10n.parentCategoryLabel,
              value: _parent?.label ?? l10n.noParentCategory,
              isEmpty: _parent == null,
              onTap: _pickParent,
            ),
          ],
        ]),
      ],
    );
  }
}
