import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/widgets/option_menu.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../../domain/entities/category.dart';
import '../../domain/services/category_sort.dart';
import '../widgets/category_avatar.dart';
import 'category_form_page.dart';
import '../../../../l10n/app_localizations.dart';

/// Màn chọn danh mục.
///
/// Là một màn hình đầy đủ chứ không phải bottom sheet: người dùng có tới mười lăm danh
/// mục chia làm nhiều nhóm, nhét vào nửa màn hình thì phải cuộn trong một khung chật.
///
/// Trả về [Category] đã chọn, hoặc null nếu người dùng quay lại. Mở với [selectedMany] thì
/// chọn được nhiều danh mục và trả về `List<Category>`.
class CategoryPickerPage extends StatefulWidget {
  final List<Category> categories;
  final Category? selected;

  /// Khác null = chế độ chọn nhiều, với các danh mục đang chọn sẵn.
  final List<Category>? selectedMany;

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
    this.selectedMany,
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

  bool get _isMulti => widget.selectedMany != null;
  late final Map<String, Category> _picked = {
    for (final c in widget.selectedMany ?? const <Category>[]) c.id: c,
  };

  /// Danh mục vừa tạo ngay trong màn này.
  final List<Category> _created = [];

  /// Chọn danh mục cha là đã gồm mọi danh mục con, nên bỏ các con đang chọn.
  void _toggle(Category category) => setState(() {
        if (_picked.remove(category.id) != null) return;
        _picked
          ..removeWhere((_, c) => c.parentCategoryId == category.id)
          ..[category.id] = category;
      });

  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _sort = _sortStore.read();
    if (_sort == CategorySort.frequency) _loadUsage();
  }

  final _sortStore = sl<CategorySortStore>();
  late CategorySort _sort;

  /// Null khi chưa đếm xong hoặc đếm hỏng: lúc đó cứ xếp theo tên.
  CategoryUsage? _usage;

  void _setSort(CategorySort sort) {
    setState(() => _sort = sort);
    _sortStore.write(sort);
    if (sort == CategorySort.frequency && _usage == null) _loadUsage();
  }

  /// Chỉ tính một năm gần đây: thói quen cũ hơn không còn đúng nữa.
  Future<void> _loadUsage() async {
    try {
      final now = DateTime.now();
      final history = await sl<TransactionRepository>().getTransactions(
        startDate: DateTime(now.year - 1, now.month, now.day),
        pageSize: 1000000,
      );
      if (mounted) setState(() => _usage = CategoryUsage.of(history, widget.categories));
    } catch (e) {
      AppLog.error('Không đếm được danh mục hay dùng', e);
    }
  }

  List<Category> _sorted(List<Category> categories, {required bool byFamily}) =>
      _sort == CategorySort.frequency
          ? _usage?.sort(categories, byFamily: byFamily) ?? categories
          : categories;

  List<Category> get _visible {
    final keyword = _keyword.trim().toLowerCase();

    return [...widget.categories, ..._created].where((c) {
      if (!_tabTypeGroups[_tab].contains(c.type)) return false;
      // Báo cáo vẫn phải xem được danh mục đang ẩn, vì lịch sử của nó còn đó.
      if (!c.isActive && widget.allowCreate && c.id != widget.selected?.id) return false;
      if (keyword.isEmpty) return true;

      // Tìm cả theo tên cha và tên nhóm: gõ "ăn uống" phải ra được "Đi chợ" nằm trong nó.
      return c.name.toLowerCase().contains(keyword) ||
          (c.parentCategoryName?.toLowerCase().contains(keyword) ?? false) ||
          (c.groupName?.toLowerCase().contains(keyword) ?? false);
    }).toList();
  }

  /// Mỗi danh mục cha một thẻ, kèm các con của nó.
  ///
  /// Con mồ côi (cha bị lọc mất vì đang ẩn hoặc không khớp từ khoá) thì đứng riêng một thẻ —
  /// không thì gõ đúng tên một danh mục con sẽ làm nó biến mất luôn.
  List<({Category parent, List<Category> children})> get _families {
    final visible = _visible;
    final ids = {for (final c in visible) c.id};

    return [
      for (final parent in _sorted(
        visible.where((c) => !ids.contains(c.parentCategoryId)).toList(),
        byFamily: true,
      ))
        (
          parent: parent,
          children: _sorted(
            visible.where((c) => c.parentCategoryId == parent.id).toList(),
            byFamily: false,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final families = _families;
    // Tab Vay/Nợ không có nút tạo: xem [CategoryFormPage].
    final canCreate = widget.allowCreate && _tab != 2;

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
          OptionMenuButton(
            options: () => [
              MenuOption.choices(
                icon: Icons.sort,
                label: l10n.sortCategories,
                choices: [
                  for (final (sort, label) in [
                    (CategorySort.name, l10n.sortByName),
                    (CategorySort.frequency, l10n.sortByFrequency),
                  ])
                    MenuChoice(
                      label: label,
                      selected: sort == _sort,
                      onTap: () => _setSort(sort),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.showTypeTabs) _buildTabs(l10n),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                if (canCreate) _buildCreateButton(l10n),
                if (families.isEmpty) _buildEmpty(l10n),
                for (final family in families) _buildFamilyCard(family.parent, family.children),
              ],
            ),
          ),
          _buildSearch(l10n),
          if (_isMulti) _buildDone(l10n),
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
    if (created == null || !mounted) return;
    if (!_isMulti) {
      Navigator.pop(context, created);
      return;
    }
    _created.add(created);
    _toggle(created);
  }

  Widget _buildDone(AppLocalizations l10n) => Container(
        color: AppTheme.cardColor,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _picked.isEmpty
                  ? null
                  : () => Navigator.pop(context, _picked.values.toList()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                l10n.doneWithCount(_picked.length),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      );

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

  Widget _buildCreateButton(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _create,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(color: AppTheme.primaryColor, shape: BoxShape.circle),
                  child: const Icon(Icons.add, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.newCategory,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFamilyCard(Category parent, List<Category> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _buildRow(parent),
            for (final child in children) ...[
              Divider(height: 1, indent: _textStart, color: AppTheme.subtleColor),
              CustomPaint(
                painter: _BranchPainter(
                  color: AppTheme.textSecondary.withValues(alpha: 0.45),
                  isFirst: child == children.first,
                  isLast: child == children.last,
                ),
                child: _buildRow(child, isChild: true),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Tên cha và tên con thẳng hàng nhau; con chỉ khác ở biểu tượng nhỏ hơn và đường nối.
  static const double _textStart = 72;
  static const double _iconEnd = 56;

  Widget _buildRow(Category category, {bool isChild = false}) {
    final size = isChild ? 28.0 : 40.0;
    final parent = _picked[category.parentCategoryId];
    final isPicked = _isMulti
        ? _picked.containsKey(category.id)
        : category.id == widget.selected?.id;

    return InkWell(
      onTap: !_isMulti
          ? () => Navigator.pop(context, category)
          : parent != null
              ? null
              : () => _toggle(category),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: EdgeInsets.fromLTRB(_iconEnd - size, 10, 16, 10),
          child: Row(
            children: [
              CategoryAvatar(category: category, size: size),
              const SizedBox(width: _textStart - _iconEnd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: TextStyle(fontSize: 16, color: AppTheme.textPrimary),
                    ),
                    if (parent != null)
                      Text(
                        AppLocalizations.of(context)!.includedInParent(parent.name),
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                  ],
                ),
              ),
              if (isPicked || parent != null)
                Icon(
                  Icons.check_circle,
                  color: AppTheme.primaryColor.withValues(alpha: isPicked ? 1 : 0.4),
                  size: 22,
                )
              else if (_isMulti)
                Icon(Icons.radio_button_unchecked, color: AppTheme.textSecondary, size: 22),
            ],
          ),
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
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide.none,
    );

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
            // Theme chung đặt riêng viền cho từng trạng thái nên phải đè đủ cả ba.
            border: border,
            enabledBorder: border,
            focusedBorder: border,
          ),
        ),
      ),
    );
  }
}

/// Đường nối từ danh mục cha xuống từng danh mục con.
class _BranchPainter extends CustomPainter {
  static const double _x = 20;
  static const double _iconStart = 28;
  static const double _radius = 8;

  /// Lấn lên dòng trên cho tới khi chạm biểu tượng cha, hoặc nối liền với nhánh trước.
  static const double _reachUp = 22;

  final Color color;
  final bool isFirst;
  final bool isLast;

  const _BranchPainter({required this.color, required this.isFirst, required this.isLast});

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final path = Path()
      ..moveTo(_x, isFirst ? -_reachUp : -1)
      ..lineTo(_x, middle - _radius)
      ..quadraticBezierTo(_x, middle, _x + _radius, middle)
      ..lineTo(_iconStart, middle);
    if (!isLast) {
      path
        ..moveTo(_x, middle - _radius)
        ..lineTo(_x, size.height);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_BranchPainter old) => 
      old.color != color || old.isFirst != isFirst || old.isLast != isLast;
}
