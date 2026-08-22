import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../category/domain/entities/category.dart';
import '../cubit/budget_cubit.dart';
import '../../domain/requests/create_budget_request.dart';

class BudgetFormPage extends StatefulWidget {
  const BudgetFormPage({super.key});

  @override
  State<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends State<BudgetFormPage> {

  late final BudgetCubit _budgetCubit;
  final _amountController = TextEditingController();
  final _amountFocusNode = FocusNode();

  Category? _selectedCategory;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  bool _isRepeatBudget = false;

  bool get isEditing => false;

  /// Danh mục lấy từ API. Trước đây là danh sách bịa với id '1'..'8' — gửi lên server
  /// sẽ hỏng vì id thật là Guid.
  List<Category> _categories = [];
  bool _loadingCategories = true;

  @override
  void initState() {
    super.initState();
    _budgetCubit = sl<BudgetCubit>();
    _loadCategories();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month + 1, 0);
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

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  bool get _canSave {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;
    return amount > 0;
  }

  IconData _getCategoryIcon(String icon) {
    switch (icon) {
      case 'total':
        return Icons.account_balance_wallet_outlined;
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'coffee':
        return Icons.coffee_outlined;
      case 'car':
        return Icons.directions_car_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'entertainment':
        return Icons.sports_esports_outlined;
      case 'receipt':
        return Icons.receipt_long_outlined;
      case 'health':
        return Icons.medical_services_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return BlocProvider<BudgetCubit>.value(
      value: _budgetCubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Text('Huỷ', style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
            onPressed: () => context.pop(),
          ),
          title: const Text(
            'Thêm ngân sách',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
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
                    // Category selector
                    _buildSectionLabel('Chọn nhóm'),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _showCategoryPicker,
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
                                color: _selectedCategory != null
                                    ? _parseColor(_selectedCategory!.color).withValues(alpha: 0.1)
                                    : AppTheme.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                _selectedCategory != null
                                    ? _getCategoryIcon(_selectedCategory!.icon)
                                    : Icons.category_outlined,
                                color: _selectedCategory != null
                                    ? _parseColor(_selectedCategory!.color)
                                    : AppTheme.primaryColor,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedCategory?.name ?? 'Tổng cộng',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: _selectedCategory != null ? AppTheme.textPrimary : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down, color: AppTheme.textSecondary, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Amount input
                    _buildSectionLabel('Số tiền'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('VND', style: TextStyle(fontSize: 18, color: AppTheme.textSecondary)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _amountController,
                              focusNode: _amountFocusNode,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[\d,]+')),
                              ],
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                hintText: '0',
                                hintStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Date range
                    _buildSectionLabel('Tháng này'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, color: AppTheme.textSecondary, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${dateFormat.format(_startDate)} - ${dateFormat.format(_endDate)}',
                              style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 14),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Repeat budget toggle
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.repeat, color: AppTheme.textSecondary, size: 20),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Lặp lại ngân sách này',
                                  style: TextStyle(fontSize: 15, color: AppTheme.textPrimary),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Tự động tạo ngân sách cho tháng tiếp theo',
                                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isRepeatBudget,
                            onChanged: (value) => setState(() => _isRepeatBudget = value),
                            activeThumbColor: AppTheme.primaryColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // Save button
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
    );
  }

  Widget _buildSaveButton() {
    return Builder(
      builder: (context) => Container(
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
              onPressed: _canSave ? () => _onSave(context) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _canSave ? AppTheme.primaryColor : AppTheme.textSecondary.withValues(alpha: 0.3),
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppTheme.textSecondary.withValues(alpha: 0.1),
                disabledForegroundColor: AppTheme.textSecondary,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Lưu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Container(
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
            const Text('Chọn nhóm', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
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
              ),
            ...ListTile.divideTiles(
              context: ctx,
              tiles: _categories.map((category) {
                final isSelected = _selectedCategory?.id == category.id;
                final color = _parseColor(category.color);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_getCategoryIcon(category.icon), color: color, size: 22),
                  ),
                  title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppTheme.primaryColor, size: 22) : null,
                  onTap: () {
                    setState(() => _selectedCategory = category);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _onSave(BuildContext context) {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;
    final now = DateTime.now();

    // categoryId là Guid dạng chuỗi; bỏ trống nghĩa là ngân sách tổng cho cả tháng.
    // Không gửi walletId: ngân sách áp dụng cho mọi ví của người dùng.
    _budgetCubit.createBudget(CreateBudgetRequest(
      name: _selectedCategory?.name ?? 'Tổng cộng',
      amount: amount,
      month: now.month,
      year: now.year,
      categoryId: _selectedCategory?.id,
    ));
    context.pop();
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primaryColor;
    }
  }
}