import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/requests/create_budget_request.dart';
import '../../domain/requests/update_budget_request.dart';
import '../cubit/budget_cubit.dart';
import '../../../transaction/presentation/widgets/amount_field.dart';
import '../../../transaction/presentation/widgets/amount_keypad.dart';

/// Tham số của màn form, truyền qua `extra` của go_router.
class BudgetFormArgs {
  /// Có giá trị = sửa ngân sách này; null = tạo mới.
  final Budget? budget;

  /// Tháng đang xem ở danh sách. Ngân sách mới thuộc về tháng đó chứ không phải tháng
  /// hiện tại — xem tháng sau rồi bấm thêm mà ngân sách rơi vào tháng này là sai.
  final int? month;
  final int? year;

  const BudgetFormArgs({this.budget, this.month, this.year});
}

class BudgetFormPage extends StatefulWidget {
  final BudgetFormArgs args;

  const BudgetFormPage({super.key, this.args = const BudgetFormArgs()});

  @override
  State<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends State<BudgetFormPage> {
  late final BudgetCubit _budgetCubit;

  /// Biểu thức đang gõ cho ô "Số tiền" — xem [AmountKeypad.expression].
  String _amountExpression = '';

  /// Mở sẵn khi tạo mới vì nhập hạn mức luôn là việc đầu tiên người dùng làm — giống
  /// hành vi autofocus cũ của bàn phím hệ thống. Gán trong [initState] vì phụ thuộc
  /// [isEditing], mà [isEditing] lại đọc `widget` — chưa sẵn sàng lúc khởi tạo field.
  late bool _amountKeypadOpen;

  Category? _selectedCategory;
  late int _month;
  late int _year;
  bool _saving = false;

  /// Danh mục lấy từ API. Trước đây là danh sách bịa với id '1'..'8' — gửi lên server
  /// sẽ hỏng vì id thật là Guid.
  List<Category> _categories = [];
  bool _loadingCategories = true;

  Budget? get _editing => widget.args.budget;
  bool get isEditing => _editing != null;

  @override
  void initState() {
    super.initState();
    _budgetCubit = sl<BudgetCubit>();
    _amountKeypadOpen = !isEditing;

    final now = DateTime.now();
    _month = _editing?.month ?? widget.args.month ?? now.month;
    _year = _editing?.year ?? widget.args.year ?? now.year;

    if (_editing != null) {
      // Bỏ phần thập phân .0 cho số tròn: người dùng nhập "500000", không phải "500000.0".
      final amount = _editing!.amount;
      _amountExpression =
          amount == amount.roundToDouble() ? amount.toInt().toString() : amount.toString();
    }

    _loadCategories();
  }

  /// Ngân sách chỉ có nghĩa với danh mục chi tiêu, nên lọc bỏ thu nhập/vay nợ.
  Future<void> _loadCategories() async {
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (!mounted) return;

      setState(() {
        _categories = categories.where((c) => c.type == 2).toList();
        _loadingCategories = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCategories = false);
    }
  }

  double get _amount => AmountKeypad.evaluate(_amountExpression);

  bool get _canSave => _amount > 0 && !_saving;

  /// Tên danh mục đang chọn. Khi sửa thì lấy thẳng từ ngân sách: danh mục có thể đã bị
  /// đổi loại hoặc xoá, và dù vậy vẫn phải hiện đúng cái tên người dùng đang thấy.
  String get _categoryLabel {
    if (isEditing) return _editing!.categoryName ?? _editing!.name;
    return _selectedCategory?.name ?? 'Tổng cộng';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BudgetCubit>.value(
      value: _budgetCubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Text('Huỷ',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
            onPressed: () => _leave(Navigator.of(context)),
          ),
          title: Text(
            isEditing ? 'Sửa ngân sách' : 'Thêm ngân sách',
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Nhóm chi tiêu'),
                    const SizedBox(height: 8),
                    _buildCategoryField(),
                    const SizedBox(height: 20),

                    // AmountField tự vẽ nhãn bên trong ô, không cần nhãn riêng phía trên
                    // như các trường khác — giống cách trình bày ở màn Thêm giao dịch.
                    _buildAmountField(),
                    const SizedBox(height: 20),

                    _buildSectionLabel('Tháng áp dụng'),
                    const SizedBox(height: 8),
                    _buildMonthField(),

                    if (isEditing) ...[
                      const SizedBox(height: 8),
                      const _LockedFieldsNote(),
                    ],

                    const SizedBox(height: 16),
                    const _ExplainerCard(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
            _buildSaveButton(),
            // Bàn phím số nằm dưới nút Lưu, giống bàn phím hệ thống trồi lên.
            if (_amountKeypadOpen)
              AmountKeypad(
                expression: _amountExpression,
                onChanged: (value) => setState(() => _amountExpression = value),
                onDone: () => setState(() {
                  final value = AmountKeypad.evaluate(_amountExpression);
                  _amountExpression = value == 0 ? '' : value.toStringAsFixed(0);
                  _amountKeypadOpen = false;
                }),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
    );
  }

  Widget _buildCategoryField() {
    final color = _selectedCategory != null
        ? _parseColor(_selectedCategory!.color)
        : AppTheme.primaryColor;

    return Opacity(
      // Sửa thì không đổi được danh mục: UpdateBudgetRequest bên api/ chỉ nhận
      // name/amount/isActive.
      opacity: isEditing ? 0.6 : 1,
      child: GestureDetector(
        onTap: isEditing ? null : _showCategoryPicker,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _selectedCategory != null
                      ? _categoryIcon(_selectedCategory!.icon)
                      : Icons.category_outlined,
                  color: color,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _categoryLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: (isEditing || _selectedCategory != null)
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
              if (!isEditing)
                const Icon(Icons.arrow_drop_down,
                    color: AppTheme.textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _amountKeypadOpen ? AppTheme.primaryColor : const Color(0xFFE2E8F0),
        ),
      ),
      child: AmountField(
        label: 'Số tiền',
        expression: _amountExpression,
        currency: _editing?.currency ?? 'VND',
        isOpen: _amountKeypadOpen,
        onTap: () => setState(() => _amountKeypadOpen = true),
        onClear: () => setState(() => _amountExpression = ''),
      ),
    );
  }

  Widget _buildMonthField() {
    return Opacity(
      opacity: isEditing ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: AppTheme.textSecondary),
              tooltip: 'Tháng trước',
              onPressed: isEditing ? null : () => _shiftMonth(-1),
            ),
            Expanded(
              child: Text(
                'Tháng $_month/$_year',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              tooltip: 'Tháng sau',
              onPressed: isEditing ? null : () => _shiftMonth(1),
            ),
          ],
        ),
      ),
    );
  }

  void _shiftMonth(int delta) {
    // DateTime tự xử lý ranh giới năm: tháng 12 + 1 thành tháng 1 năm sau.
    final target = DateTime(_year, _month + delta, 1);
    setState(() {
      _month = target.month;
      _year = target.year;
    });
  }

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _canSave ? _onSave : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppTheme.textSecondary.withValues(alpha: 0.1),
              disabledForegroundColor: AppTheme.textSecondary,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(
                    isEditing ? 'Lưu thay đổi' : 'Lưu',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      // Danh sách danh mục dài hơn nửa màn hình, nên sheet phải cuộn được và cao được
      // quá 50% — để nguyên Column thường thì nó tràn và mấy nhóm cuối không bấm tới.
      isScrollControlled: true,
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Chọn nhóm',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 16),
              if (_loadingCategories)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else if (_categories.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Chưa tải được danh mục. Kiểm tra kết nối rồi thử lại.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      // "Tổng cộng" là ngân sách không bó theo danh mục — phải chọn
                      // lại được sau khi đã trót chọn một nhóm.
                      _categoryTile(
                        ctx: ctx,
                        icon: Icons.account_balance_wallet_outlined,
                        color: AppTheme.primaryColor,
                        name: 'Tổng cộng',
                        subtitle: 'Hạn mức cho toàn bộ chi tiêu trong tháng',
                        selected: _selectedCategory == null,
                        onTap: () => setState(() => _selectedCategory = null),
                      ),
                      ...ListTile.divideTiles(
                        context: ctx,
                        tiles: _categories.map(
                          (category) => _categoryTile(
                            ctx: ctx,
                            icon: _categoryIcon(category.icon),
                            color: _parseColor(category.color),
                            name: category.name,
                            selected: _selectedCategory?.id == category.id,
                            onTap: () => setState(() => _selectedCategory = category),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryTile({
    required BuildContext ctx,
    required IconData icon,
    required Color color,
    required String name,
    String? subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      trailing: selected
          ? const Icon(Icons.check_circle, color: AppTheme.primaryColor, size: 22)
          : null,
      onTap: () {
        onTap();
        Navigator.pop(ctx);
      },
    );
  }

  /// Mỗi nhóm chỉ được một ngân sách trong một tháng — API từ chối trùng bằng 400.
  ///
  /// Phải kiểm ở đây vì tạo ngân sách đi qua hàng đợi ngoại tuyến: repository ghi vào
  /// SQLite rồi trả về ngay, nên lỗi 400 của server rơi vào lượt đồng bộ sau và người
  /// dùng không bao giờ thấy. Không kiểm thì bản ghi cục bộ tồn tại mãi mà server không
  /// có, và người dùng tưởng đã tạo xong.
  Future<String?> _duplicateMessage() async {
    final existing = await sl<BudgetRepository>().getBudgets(month: _month, year: _year);

    final clash = existing.where((b) => b.categoryId == _selectedCategory?.id).firstOrNull;
    if (clash == null) return null;

    return _selectedCategory == null
        ? 'Tháng $_month/$_year đã có ngân sách tổng. Hãy sửa ngân sách đó thay vì tạo mới.'
        : 'Tháng $_month/$_year đã có ngân sách cho nhóm ${_selectedCategory!.name}.';
  }

  Future<void> _onSave() async {
    final navigator = Navigator.of(context);
    setState(() => _saving = true);

    try {
      if (!isEditing) {
        final duplicate = await _duplicateMessage();
        if (duplicate != null) {
          if (!mounted) return;
          setState(() => _saving = false);
          AppLog.error(duplicate);
          return;
        }
      }

      if (isEditing) {
        await _budgetCubit.updateBudget(
          _editing!.id,
          UpdateBudgetRequest(amount: _amount),
        );
      } else {
        // categoryId là Guid dạng chuỗi; bỏ trống nghĩa là ngân sách tổng cho cả tháng.
        // Không gửi walletId: ngân sách áp dụng cho mọi ví của người dùng.
        await _budgetCubit.createBudget(CreateBudgetRequest(
          name: _selectedCategory?.name ?? 'Tổng cộng',
          amount: _amount,
          month: _month,
          year: _year,
          categoryId: _selectedCategory?.id,
        ));
      }

      if (!mounted) return;
      AppLog.info(isEditing ? 'Đã cập nhật ngân sách' : 'Đã tạo ngân sách');
      _leave(navigator);
    } catch (e) {
      if (!mounted) return;

      // Giữ nguyên form để sửa rồi thử lại — lỗi hay gặp nhất là đã có ngân sách cho
      // cùng danh mục và tháng, và người dùng chỉ cần đổi tháng là xong.
      setState(() => _saving = false);
      AppLog.error('Không lưu được: ${AppException.from(e).message}');
    }
  }

  /// Mở form bằng deep link trên web thì nó là route duy nhất, `pop` sẽ để lại màn hình
  /// trắng. Lúc đó đưa về danh sách ngân sách.
  void _leave(NavigatorState navigator) {
    if (navigator.canPop()) {
      navigator.pop(true);
    } else {
      context.go('/budgets');
    }
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primaryColor;
    }
  }

  IconData _categoryIcon(String icon) => switch (icon) {
        'total' => Icons.account_balance_wallet_outlined,
        'restaurant' => Icons.restaurant_outlined,
        'coffee' => Icons.coffee_outlined,
        'car' => Icons.directions_car_outlined,
        'shopping' => Icons.shopping_bag_outlined,
        'entertainment' => Icons.sports_esports_outlined,
        'receipt' => Icons.receipt_long_outlined,
        'health' => Icons.medical_services_outlined,
        _ => Icons.category_outlined,
      };
}

class _LockedFieldsNote extends StatelessWidget {
  const _LockedFieldsNote();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        'Không đổi được nhóm và tháng sau khi tạo. Muốn đổi thì xoá ngân sách này rồi '
        'tạo lại.',
        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
      ),
    );
  }
}

/// Ngân sách có vài luật dễ hiểu nhầm, nói rõ ngay trong form thay vì để người dùng đoán.
class _ExplainerCard extends StatelessWidget {
  const _ExplainerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cách tính ngân sách',
            style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          SizedBox(height: 6),
          Text(
            'Số đã tiêu chỉ tính giao dịch chi trong tháng và ở ví cùng loại tiền. Giao '
            'dịch ghi trước cho tháng sau chưa được tính vào. Mỗi nhóm chỉ có một ngân '
            'sách trong một tháng.',
            style: TextStyle(color: AppTheme.textSecondary, height: 1.4, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
