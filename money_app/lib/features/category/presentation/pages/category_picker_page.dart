import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_icons.dart';
import '../../domain/entities/category.dart';
import 'category_form_page.dart';
import '../../../../l10n/app_localizations.dart';

/// Màn chọn danh mục.
///
/// Là một màn hình đầy đủ chứ không phải bottom sheet: người dùng có tới mười lăm danh
/// mục chia làm nhiều nhóm, nhét vào nửa màn hình thì phải cuộn trong một khung chật.
///
/// Trả về [Category] đã chọn, hoặc null nếu người dùng quay lại.
class CategoryPickerPage extends StatefulWidget {
  final List<Category> categories;
  final Category? selected;

  /// Tab mở sẵn: 0 = khoản chi, 1 = khoản thu, 2 = vay/nợ.
  final int initialTab;

  /// Ẩn thanh tab khi chỗ gọi đã tự chọn sẵn đúng một loại giao dịch từ trước (ví dụ
  /// ngân sách chỉ có nghĩa với chi tiêu, giao dịch định kỳ đã chọn loại bằng chip
  /// riêng) — hiện đủ ba tab lúc đó chỉ khiến người dùng chọn nhầm loại không hợp lệ.
  final bool showTypeTabs;

  /// Có nút tạo danh mục mới. Màn báo cáo thì không: danh mục vừa tạo chưa có gì để xem.
  final bool allowCreate;

  const CategoryPickerPage({
    super.key,
    required this.categories,
    this.selected,
    this.initialTab = 0,
    this.showTypeTabs = true,
    this.allowCreate = true,
  });

  @override
  State<CategoryPickerPage> createState() => _CategoryPickerPageState();
}

class _CategoryPickerPageState extends State<CategoryPickerPage> {
  /// Thứ tự tab -> các mã loại giao dịch của API hiện trong tab đó. Tab "Vay/Nợ" gộp cả
  /// hai chiều: 3 = đi vay/thu nợ (tiền vào), 6 = trả nợ/cho vay (tiền ra) — khác nhau ở
  /// dấu cộng/trừ số dư ví, nhưng người dùng chọn đúng chiều qua chính tên danh mục.
  static const _tabTypeGroups = [
    [2],
    [1],
    [3, 6],
  ];

  late int _tab;
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  List<Category> get _visible {
    final keyword = _keyword.trim().toLowerCase();

    return widget.categories.where((c) {
      if (!_tabTypeGroups[_tab].contains(c.type)) return false;
      // Báo cáo vẫn phải xem được danh mục đang ẩn, vì lịch sử của nó còn đó.
      if (!c.isActive && widget.allowCreate && c.id != widget.selected?.id) return false;
      if (keyword.isEmpty) return true;

      // Tìm cả theo tên nhóm: gõ "ăn" phải ra được mọi danh mục trong nhóm Ăn uống.
      return c.name.toLowerCase().contains(keyword) ||
          (c.groupName?.toLowerCase().contains(keyword) ?? false);
    }).toList();
  }

  /// Gom theo nhóm, giữ nguyên thứ tự nhóm xuất hiện lần đầu.
  Map<String, List<Category>> get _grouped {
    final groups = <String, List<Category>>{};

    for (final category in _visible) {
      // Dữ liệu cache cũ chưa có tên nhóm; dồn vào một thẻ chung thay vì bỏ đi.
      groups
          .putIfAbsent(category.groupName ?? AppLocalizations.of(context)!.otherGroup, () => [])
          .add(category);
    }

    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = _grouped;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.chooseCategory,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          // Tab Vay/Nợ không có: xem [CategoryFormPage].
          if (widget.allowCreate && _tab != 2)
            IconButton(
              icon: Icon(Icons.add, color: AppTheme.textPrimary),
              tooltip: l10n.addCategory,
              onPressed: _create,
            ),
        ],
      ),
      body: Column(
        children: [
          if (widget.showTypeTabs) _buildTabs(l10n),
          Expanded(
            child: groups.isEmpty
                ? _buildEmpty(l10n)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      for (final entry in groups.entries)
                        _buildGroupCard(entry.key, entry.value),
                    ],
                  ),
          ),
          _buildSearch(l10n),
        ],
      ),
    );
  }

  /// Tạo xong là chọn luôn: người dùng mở màn này vì thiếu đúng danh mục đó.
  Future<void> _create() async {
    final created = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryFormPage(
          initialType: _tab == 1 ? 1 : 2,
          lockType: !widget.showTypeTabs,
        ),
      ),
    );
    if (created != null && mounted) Navigator.pop(context, created);
  }

  Widget _buildTabs(AppLocalizations l10n) {
    final tabLabels = [l10n.tabExpense, l10n.tabIncome, l10n.tabDebt];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.subtleColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabLabels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _tab = i),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _tab == i ? AppTheme.cardColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tabLabels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: _tab == i ? FontWeight.w600 : FontWeight.normal,
                      color: _tab == i ? AppTheme.textPrimary : AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGroupCard(String groupName, List<Category> items) {
    final ordered = _orderedByHierarchy(items);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Text(
                  groupName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < ordered.length; i++)
            _buildRow(
              ordered[i].category,
              isChild: ordered[i].isChild,
              isLast: i == ordered.length - 1,
            ),
        ],
      ),
    );
  }

  /// Xếp cha ngay trước các con của nó, để vẽ được cây 2 cấp bằng một danh sách phẳng
  /// thay vì phải lồng widget theo cây thật.
  ///
  /// Con mồ côi (cha bị lọc mất vì tìm kiếm không khớp) thì coi như cấp cao nhất —
  /// không thì gõ tìm đúng tên một danh mục con sẽ làm nó biến mất luôn.
  List<({Category category, bool isChild})> _orderedByHierarchy(List<Category> items) {
    final byId = {for (final c in items) c.id: c};
    bool isVisibleParent(Category c) => c.parentCategoryId == null || !byId.containsKey(c.parentCategoryId);

    final parents = items.where(isVisibleParent).toList();
    final result = <({Category category, bool isChild})>[];

    for (final parent in parents) {
      result.add((category: parent, isChild: false));
      for (final child in items.where((c) => c.parentCategoryId == parent.id)) {
        result.add((category: child, isChild: true));
      }
    }

    return result;
  }

  Widget _buildRow(Category category, {required bool isLast, bool isChild = false}) {
    final color = parseCategoryColor(category.color);
    final isSelected = category.id == widget.selected?.id;
    final size = isChild ? 32.0 : 40.0;

    return InkWell(
      onTap: () => Navigator.pop(context, category),
      child: Container(
        padding: EdgeInsets.fromLTRB(isChild ? 40 : 16, 12, 16, 12),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(bottom: BorderSide(color: AppTheme.subtleColor)),
        ),
        child: Row(
          children: [
            // Con thụt lề + icon nhỏ hơn cha — đủ để phân biệt cấp mà không cần vẽ
            // đường nối, vì tối đa chỉ có 2 cấp.
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(categoryIcon(category.icon), color: Colors.white, size: isChild ? 16 : 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                category.name,
                style: TextStyle(
                  fontSize: isChild ? 15 : 16,
                  color: isChild ? AppTheme.textSecondary : AppTheme.textPrimary,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: AppTheme.primaryColor, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          _keyword.isEmpty
              ? l10n.noCategoriesForThisType
              : l10n.noCategoriesMatching(_keyword),
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      ),
    );
  }

  /// Ô tìm kiếm đặt dưới cùng, trong tầm ngón cái — danh sách dài thì đây là cách nhanh
  /// nhất để tới đúng danh mục.
  Widget _buildSearch(AppLocalizations l10n) {
    return Container(
      color: AppTheme.cardColor,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SafeArea(
        top: false,
        child: TextField(
          onChanged: (value) => setState(() => _keyword = value),
          decoration: InputDecoration(
            hintText: l10n.search,
            prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
            filled: true,
            fillColor: AppTheme.subtleColor,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}
