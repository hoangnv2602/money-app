import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../category/presentation/pages/category_picker_page.dart';
import '../../../../core/utils/category_icons.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/requests/create_budget_request.dart';
import '../../domain/requests/update_budget_request.dart';
import '../cubit/budget_cubit.dart';
import '../../../../core/widgets/form_card.dart';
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
                    FormCard(children: [
                      _buildCategoryField(),
                      const FormDivider(),
                      _buildAmountField(),
                      const FormDivider(),
                      _buildMonthField(),
                    ]),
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

  Widget _buildCategoryField() {
    final color = _selectedCategory != null
        ? parseCategoryColor(_selectedCategory!.color)
        : AppTheme.primaryColor;

    return Opacity(
      // Sửa thì không đổi được danh mục: UpdateBudgetRequest bên api/ chỉ nhận
      // name/amount/isActive.
      opacity: isEditing ? 0.6 : 1,
      child: FormFieldRow(
        icon: _selectedCategory != null ? categoryIcon(_selectedCategory!.icon) : Icons.category_outlined,
        iconColor: color,
        label: 'Danh mục',
        value: _categoryLabel,
        valueColor: (isEditing || _selectedCategory != null) ? null : AppTheme.textSecondary,
        onTap: isEditing ? null : _showCategoryPicker,
        trailing: isEditing || _selectedCategory == null
            ? null
            // "Tổng cộng" (bỏ chọn danh mục) không nằm trong màn chọn — xoá thẳng ở đây,
            // giống cách các trường tuỳ chọn khác trong app cho xoá bằng dấu X cạnh mũi tên.
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _selectedCategory = null),
                    child: const Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                ],
              ),
      ),
    );
  }

  Widget _buildAmountField() {
    return AmountField(
      label: 'Số tiền',
      expression: _amountExpression,
      currency: _editing?.currency ?? 'VND',
      isOpen: _amountKeypadOpen,
      onTap: () => setState(() => _amountKeypadOpen = true),
      onClear: () => setState(() => _amountExpression = ''),
    );
  }

  Widget _buildMonthField() {
    return Opacity(
      opacity: isEditing ? 0.6 : 1,
      child: Row(
        children: [
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.chevron_left, color: AppTheme.textSecondary),
            tooltip: 'Tháng trước',
            onPressed: isEditing ? null : () => _shiftMonth(-1),
          ),
          Expanded(
            child: Column(
              children: [
                const Text('Tháng áp dụng',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 2),
                Text(
                  'Tháng $_month/$_year',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            tooltip: 'Tháng sau',
            onPressed: isEditing ? null : () => _shiftMonth(1),
          ),
          const SizedBox(width: 4),
        ],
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

  /// Dùng chung đúng một màn chọn danh mục với form thêm giao dịch/giao dịch định kỳ.
  ///
  /// Ngân sách chỉ có nghĩa với danh mục chi tiêu ([_loadCategories] đã lọc sẵn type
  /// 2), nên ẩn thanh tab — hiện đủ ba tab Thu nhập/Vay nợ chỉ khiến chọn nhầm loại
  /// không hợp lệ cho ngân sách. "Tổng cộng" (bỏ chọn danh mục) không nằm trong màn
  /// chọn này, xem nút xoá cạnh mũi tên ở [_buildCategoryField].
  Future<void> _showCategoryPicker() async {
    if (_loadingCategories) return;

    final picked = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: _categories,
          selected: _selectedCategory,
          showTypeTabs: false,
        ),
      ),
    );

    if (picked != null) setState(() => _selectedCategory = picked);
  }

  /// Mỗi danh mục chỉ được một ngân sách trong một tháng — API từ chối trùng bằng 400.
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
        : 'Tháng $_month/$_year đã có ngân sách cho danh mục ${_selectedCategory!.name}.';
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

}

class _LockedFieldsNote extends StatelessWidget {
  const _LockedFieldsNote();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        'Không đổi được danh mục và tháng sau khi tạo. Muốn đổi thì xoá ngân sách này rồi '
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
            'dịch ghi trước cho tháng sau chưa được tính vào. Mỗi danh mục chỉ có một ngân '
            'sách trong một tháng.',
            style: TextStyle(color: AppTheme.textSecondary, height: 1.4, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
