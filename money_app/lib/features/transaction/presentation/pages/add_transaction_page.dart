import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../category/domain/entities/category.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../cubit/transaction_cubit.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _amountFocusNode = FocusNode();

  int _selectedTabIndex = 0;
  Wallet? _selectedWallet;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _showMoreDetails = false;

  static const _expenseCategories = [
    Category(id: '1', name: 'Học phí', icon: 'school', color: '#3B82F6', type: 2),
    Category(id: '2', name: 'Mua sắm', icon: 'shopping_bag', color: '#F97316', type: 2),
    Category(id: '3', name: 'Hóa đơn', icon: 'receipt_long', color: '#8B5CF6', type: 2),
    Category(id: '4', name: 'Ăn uống', icon: 'restaurant', color: '#EF4444', type: 2),
    Category(id: '5', name: 'Di chuyển', icon: 'directions_car', color: '#22C55E', type: 2),
    Category(id: '6', name: 'Giải trí', icon: 'sports_esports', color: '#EC4899', type: 2),
    Category(id: '7', name: 'Sức khỏe', icon: 'medical_services', color: '#14B8A6', type: 2),
    Category(id: '8', name: 'Nhà cửa', icon: 'home', color: '#84CC16', type: 2),
  ];

  static const _incomeCategories = [
    Category(id: '9', name: 'Lương', icon: 'work', color: '#22C55E', type: 1),
    Category(id: '10', name: 'Thưởng', icon: 'card_giftcard', color: '#10B981', type: 1),
    Category(id: '11', name: 'Đầu tư', icon: 'trending_up', color: '#059669', type: 1),
    Category(id: '12', name: 'Cho thuê', icon: 'house', color: '#047857', type: 1),
  ];

  static const _loanCategories = [
    Category(id: '13', name: 'Vay', icon: 'borrow', color: '#EF4444', type: 3),
    Category(id: '14', name: 'Cho vay', icon: 'lend', color: '#22C55E', type: 3),
    Category(id: '15', name: 'Nợ', icon: 'warning', color: '#F97316', type: 3),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    setState(() {
      _selectedTabIndex = _tabController.index;
      _selectedCategory = null;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  List<Category> get _currentCategories {
    return switch (_selectedTabIndex) {
      0 => _expenseCategories,
      1 => _incomeCategories,
      2 => _loanCategories,
      _ => _expenseCategories,
    };
  }

  bool get _canSave {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;
    return amount > 0 && _selectedWallet != null && _selectedCategory != null;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, d MMMM y', 'vi');

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TransactionCubit>()),
        BlocProvider(create: (_) => sl<WalletCubit>()..loadWallets()),
      ],
      child: Builder(
        builder: (context) {
          return BlocListener<TransactionCubit, TransactionState>(
            listener: (context, state) {
              if (state is TransactionLoaded) {
                Navigator.pop(context);
              } else if (state is TransactionError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: const Icon(
                                    Icons.close,
                                    color: AppTheme.textSecondary,
                                    size: 22,
                                  ),
                                ),
                                const Expanded(
                                  child: Text(
                                    'Thêm mới giao dịch',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 22),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  children: [
                                    _buildTabBar(),
                                    _buildWalletSelector(),
                                    _buildDivider(),
                                    _buildAmountInput(),
                                    _buildDivider(),
                                    _buildCategorySection(),
                                    _buildDivider(),
                                    _buildNotesInput(),
                                    _buildDivider(),
                                    _buildDatePicker(dateFormat),
                                    _buildDivider(),
                                    _buildMoreDetailsToggle(),
                                    if (_showMoreDetails) ...[
                                      _buildDivider(),
                                      _buildMoreDetails(),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                      _buildSaveButton(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1);
  }

  Widget _buildTabBar() {
    const labels = ['Khoản chi', 'Khoản thu', 'Vay/Nợ'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.all(4),
        child: Row(
          children: List.generate(3, (index) {
            final isSelected = _selectedTabIndex == index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTabIndex = index;
                    _selectedCategory = null;
                  });
                  _tabController.animateTo(index);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    labels[index],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildWalletSelector() {
    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) {
        final walletList = state is WalletLoaded ? state.wallets : <Wallet>[];

        return GestureDetector(
          onTap: () => _showWalletPicker(context, walletList),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _selectedWallet?.name ?? 'Chọn tài khoản',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: AppTheme.textSecondary, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAmountInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.attach_money,
              color: AppTheme.primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Text('VND', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _amountController,
              focusNode: _amountFocusNode,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d,]+')),
              ],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: '0',
                hintStyle: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          const Text('Số tiền', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildCategorySection() {
    return GestureDetector(
      onTap: () => _showCategoryPicker(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (_selectedCategory != null
                    ? _parseColor(_selectedCategory!.color)
                    : AppTheme.primaryColor).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _selectedCategory != null
                    ? _getCategoryIcon(_selectedCategory!.icon)
                    : Icons.category_outlined,
                color: _selectedCategory != null
                    ? _parseColor(_selectedCategory!.color)
                    : AppTheme.primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _selectedCategory?.name ?? 'Chọn nhóm',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _selectedCategory != null
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.edit_note_outlined,
              color: AppTheme.primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _notesController,
              maxLines: 2,
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Nội dung',
                hintStyle: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(DateFormat dateFormat) {
    return GestureDetector(
      onTap: _showDatePicker,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.calendar_today_outlined,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                dateFormat.format(_selectedDate),
                style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreDetailsToggle() {
    return GestureDetector(
      onTap: () => setState(() => _showMoreDetails = !_showMoreDetails),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _showMoreDetails ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Chi tiết thêm',
                style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreDetails() {
    return Column(
      children: [
        _buildDetailRow('Người tham gia', Icons.person_add_alt_1_outlined),
        _buildDetailRow('Địa điểm', Icons.location_on_outlined),
        _buildDetailRow('Gắn thẻ', Icons.label_outline),
      ],
    );
  }

  Widget _buildDetailRow(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 14),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Builder(
      builder: (context) {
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
                onPressed: _canSave ? () => _onSave(context) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _canSave
                      ? AppTheme.primaryColor
                      : AppTheme.textSecondary.withValues(alpha: 0.3),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppTheme.textSecondary.withValues(alpha: 0.1),
                  disabledForegroundColor: AppTheme.textSecondary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Lưu',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showWalletPicker(BuildContext context, List<Wallet> walletList) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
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
            const Text(
              'Chọn ví',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (walletList.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Chưa có ví nào. Hãy tạo ví trước!',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              )
            else
              ...ListTile.divideTiles(
                context: ctx,
                tiles: walletList.map((wallet) {
                  final isSelected = _selectedWallet?.id == wallet.id;
                  final color = _parseColor(wallet.color);

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getWalletIconForType(wallet.walletType),
                        color: color,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      wallet.name,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: AppTheme.primaryColor, size: 22)
                        : Text(
                            '${NumberFormat.currency(symbol: '', decimalDigits: 0).format(wallet.balance)} đ',
                            style: TextStyle(
                              color: wallet.balance < 0 ? Colors.red : AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                    onTap: () {
                      setState(() => _selectedWallet = wallet);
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

  void _showCategoryPicker(BuildContext context) {
    final categories = _currentCategories;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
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
            Text(
              switch (_selectedTabIndex) {
                0 => 'Chi tiêu',
                1 => 'Thu nhập',
                _ => 'Vay/Nợ',
              },
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.75,
                ),
                itemCount: categories.length,
                itemBuilder: (ctx, index) {
                  final category = categories[index];
                  final isSelected = _selectedCategory?.id == category.id;
                  final color = _parseColor(category.color);

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedCategory = category);
                      Navigator.pop(ctx);
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: isSelected ? color : color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: isSelected
                                ? Border.all(color: color, width: 2)
                                : null,
                          ),
                          child: Icon(
                            _getCategoryIcon(category.icon),
                            color: isSelected ? Colors.white : color,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          category.name,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? color : AppTheme.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showDatePicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _onSave(BuildContext context) {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;

    final transactionType = switch (_selectedTabIndex) {
      0 => 2,
      1 => 1,
      _ => 3,
    };

    final data = {
      'bookId': 1,
      'walletId': _selectedWallet!.id,
      'categoryId': int.tryParse(_selectedCategory!.id) ?? _selectedCategory!.id.hashCode,
      'description': _notesController.text.isEmpty
          ? (_selectedCategory?.name ?? 'Giao dịch')
          : _notesController.text,
      'amount': amount,
      'transactionType': transactionType,
      'transactionDate': _selectedDate.toUtc().toIso8601String(),
      'note': _notesController.text,
    };

    context.read<TransactionCubit>().addTransaction(data);
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primaryColor;
    }
  }

  IconData _getCategoryIcon(String icon) {
    return switch (icon) {
      'school' => Icons.school_outlined,
      'shopping_bag' => Icons.shopping_bag_outlined,
      'receipt_long' => Icons.receipt_long_outlined,
      'restaurant' => Icons.restaurant_outlined,
      'directions_car' => Icons.directions_car_outlined,
      'sports_esports' => Icons.sports_esports_outlined,
      'medical_services' => Icons.medical_services_outlined,
      'home' => Icons.home_outlined,
      'work' => Icons.work_outlined,
      'card_giftcard' => Icons.card_giftcard_outlined,
      'trending_up' => Icons.trending_up,
      'house' => Icons.house_outlined,
      'borrow' => Icons.arrow_forward,
      'lend' => Icons.arrow_back,
      _ => Icons.category_outlined,
    };
  }

  IconData _getWalletIconForType(int walletType) {
    return switch (walletType) {
      1 => Icons.account_balance_wallet_outlined,
      2 => Icons.link,
      3 => Icons.credit_card_outlined,
      4 => Icons.savings_outlined,
      _ => Icons.account_balance_wallet_outlined,
    };
  }
}

class AddTransactionSheet extends StatelessWidget {
  final double height;

  const AddTransactionSheet({required this.height, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: const AddTransactionPage(),
    );
  }
}