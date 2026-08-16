import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../cubit/transaction_cubit.dart';
import '../widgets/amount_keypad.dart';
import '../../domain/entities/transaction.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/utils/app_log.dart';

class AddTransactionPage extends StatefulWidget {
  /// Giao dịch đang sửa. Null = tạo mới.
  final Transaction? existing;

  /// Điền sẵn theo một giao dịch cũ nhưng vẫn tạo bản ghi mới (nút "Sao chép").
  final Transaction? template;

  const AddTransactionPage({super.key, this.existing, this.template});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _amountController = TextEditingController();

  /// Biểu thức đang gõ trên bàn phím riêng, ví dụ "45000+5000".
  String _amountExpression = '';

  /// Bàn phím số đang mở hay không. Mở sẵn khi vào màn hình vì nhập tiền luôn là
  /// việc đầu tiên người dùng làm.
  bool _keypadOpen = true;
  final _notesController = TextEditingController();

  late final TransactionCubit _transactionCubit;
  late final WalletCubit _walletCubit;

  int _selectedTabIndex = 0;
  Wallet? _selectedWallet;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _showMoreDetails = false;

  /// Danh mục lấy từ API. Trước đây là 15 danh mục cứng với id '1'..'15' — gửi lên
  /// server là hỏng vì id thật là Guid, nên nút Lưu chưa bao giờ chạy được.
  List<Category> _categories = [];
  bool _loadingCategories = true;
  String? _categoryError;

  /// Đang gửi lên server; chặn bấm Lưu hai lần thành hai giao dịch.
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _transactionCubit = sl<TransactionCubit>();
    _walletCubit = sl<WalletCubit>()..loadWallets();
    _tabController = TabController(length: 3, vsync: this);

    final source = widget.existing ?? widget.template;
    if (source != null) _prefill(source);

    _tabController.addListener(_onTabChanged);
    _loadCategories();
  }

  bool get _isEditing => widget.existing != null;

  /// Điền sẵn từ một giao dịch có sẵn.
  ///
  /// Ví và danh mục phải khớp lại theo id sau khi danh sách tải xong (xem
  /// [_loadCategories] và phần chọn ví), ở đây chỉ đặt những gì không cần chờ mạng.
  void _prefill(Transaction source) {
    _selectedTabIndex = switch (source.type) {
      TransactionType.income => 1,
      TransactionType.debt => 2,
      _ => 0,
    };

    _tabController.index = _selectedTabIndex;
    _selectedDate = source.transactionDate;
    _notesController.text = source.note ?? '';

    _amountExpression = source.amount.toStringAsFixed(0);
    _amountController.text = _amountExpression;

    // Số tiền đã có sẵn nên không cần bật bàn phím lên che mất phần còn lại.
    _keypadOpen = false;
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (!mounted) return;

      final source = widget.existing ?? widget.template;

      setState(() {
        _categories = categories;
        _loadingCategories = false;

        // Danh mục của giao dịch đang sửa chỉ khớp lại được sau khi danh sách về.
        if (source?.categoryId != null) {
          _selectedCategory =
              categories.where((c) => c.id == source!.categoryId).firstOrNull;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _categoryError = e.toString();
        _loadingCategories = false;
      });
    }
  }

  void _onTabChanged() {
    setState(() {
      _selectedTabIndex = _tabController.index;
      // Danh mục thuộc về loại giao dịch, đổi loại thì lựa chọn cũ không còn hợp lệ.
      _selectedCategory = null;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Danh mục lọc theo tab: 2 = chi tiêu, 1 = thu nhập, 3 = vay/nợ — khớp
  /// TransactionType của API.
  List<Category> get _currentCategories {
    final type = _transactionTypeOfTab;
    return _categories.where((c) => c.type == type).toList();
  }

  int get _transactionTypeOfTab => switch (_selectedTabIndex) {
        1 => 1,
        2 => 3,
        _ => 2,
      };

  bool get _canSave {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;
    return !_saving &&
        amount > 0 &&
        _selectedWallet != null &&
        _selectedCategory != null;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, dd/MM/yyyy', 'vi');

    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionCubit>.value(value: _transactionCubit),
        BlocProvider<WalletCubit>.value(value: _walletCubit),
      ],
      child: Builder(
        builder: (context) {
          // Cố ý KHÔNG nghe state của cubit để đóng sheet.
          //
          // Trước đây có một BlocListener đóng sheet mỗi khi state thành
          // TransactionLoaded. Điều đó chỉ đúng khi cubit chỉ phát Loaded sau một lần
          // lưu thành công; nay nó phát Loaded ở mọi lượt nạp lại — kể cả lượt do đồng
          // bộ nền kích hoạt — nên sheet có thể tự đóng khi người dùng đang nhập dở, và
          // lúc lưu thì đóng hai lần (một từ listener, một từ _onSave) khiến go_router
          // pop luôn cả trang bên dưới.
          //
          // Việc đóng sheet thuộc về _onSave: nó biết lưu thành công hay không.
          return GestureDetector(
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
                                // Chữ "Huỷ" thay cho dấu X: rõ nghĩa hơn, và cân với
                                // nút "Lưu" ở cuối màn hình.
                                // Bọc trong nút có nền: chữ trần lẫn vào tiêu đề, phải
                                // nhìn kỹ mới biết chỗ nào bấm được.
                                SizedBox(
                                  width: 72,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Material(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(20),
                                      child: InkWell(
                                        onTap: () => Navigator.pop(context),
                                        borderRadius: BorderRadius.circular(20),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                          child: Text(
                                            'Huỷ',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    _isEditing ? 'Sửa giao dịch' : 'Thêm giao dịch',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 72),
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
                                    if (_showMoreDetails) ...[
                                      _buildDivider(),
                                      _buildMoreDetails(),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildMoreDetailsToggle(),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                      _buildSaveButton(),
                      // Bàn phím số nằm dưới nút Lưu, giống bàn phím hệ thống trồi lên.
                      if (_keypadOpen)
                        AmountKeypad(
                          expression: _amountExpression,
                          onChanged: _onAmountChanged,
                          onDone: _onAmountDone,
                        ),
                    ],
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

        // Chọn sẵn ví mặc định ngay khi danh sách ví về, đỡ một thao tác cho người dùng.
        // Đang sửa thì phải là đúng ví của giao dịch đó, không phải ví mặc định.
        if (_selectedWallet == null && walletList.isNotEmpty) {
          final sourceWalletId = (widget.existing ?? widget.template)?.walletId;

          final preferred = walletList.firstWhere(
            (w) => sourceWalletId == null ? w.isDefault : w.id == sourceWalletId,
            orElse: () => walletList.first,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _selectedWallet == null) {
              setState(() => _selectedWallet = preferred);
            }
          });
        }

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
    final hasAmount = _amountExpression.isNotEmpty;

    return GestureDetector(
      onTap: () => setState(() => _keypadOpen = true),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Mã tiền tệ đóng khung để tách hẳn khỏi con số — nhìn là biết đang nhập
            // bằng loại tiền nào của ví đang chọn.
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _keypadOpen
                      ? AppTheme.primaryColor
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Text(
                _selectedWallet?.currency ?? 'VND',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _keypadOpen ? AppTheme.primaryColor : AppTheme.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Số tiền',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  Text(
                    AmountKeypad.format(_amountExpression),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: hasAmount ? AppTheme.textPrimary : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Nút xoá nhanh: gõ nhầm một số dài thì bấm lùi từng ký tự rất mệt.
            if (hasAmount)
              GestureDetector(
                onTap: () => setState(() {
                  _amountExpression = '';
                  _amountController.text = '';
                }),
                child: const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.cancel, size: 22, color: AppTheme.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Bấm XONG: rút gọn phép tính thành kết quả rồi đóng bàn phím.
  ///
  /// Giữ nguyên "45,000+5,000" trên màn hình sau khi đã xong thì người dùng không biết
  /// cuối cùng mình ghi bao nhiêu.
  void _onAmountDone() {
    final value = AmountKeypad.evaluate(_amountExpression);

    setState(() {
      _amountExpression = value == 0 ? '' : value.toStringAsFixed(0);
      _amountController.text = value.toStringAsFixed(0);
      _keypadOpen = false;
    });
  }

  void _onAmountChanged(String expression) {
    setState(() {
      _amountExpression = expression;
      // Giữ controller đồng bộ để phần lưu và _canSave không phải biết gì về bàn phím.
      _amountController.text = AmountKeypad.evaluate(expression).toStringAsFixed(0);
    });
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
                hintText: 'Ghi chú',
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          // Hai nút lùi/tiến một ngày: ghi bù cho hôm qua là thao tác thường xuyên
          // nhất, mở lịch chỉ để chọn ngày ở xa.
          _buildDayStep(Icons.chevron_left, -1),
          Expanded(
            child: GestureDetector(
              onTap: _showDatePicker,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  dateFormat.format(_selectedDate),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ),
          ),
          _buildDayStep(Icons.chevron_right, 1),
        ],
      ),
    );
  }

  Widget _buildDayStep(IconData icon, int days) {
    // Không cho chọn ngày quá xa ở tương lai thì cũng không cần chặn ở đây: người dùng
    // chủ động ghi trước, sổ giao dịch có hẳn một kỳ "Tương lai" cho việc đó.
    return GestureDetector(
      onTap: () => setState(
        () => _selectedDate = _selectedDate.add(Duration(days: days)),
      ),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.primaryColor.withValues(alpha: 0.08),
        ),
        child: Icon(icon, size: 20, color: AppTheme.primaryColor),
      ),
    );
  }

  Widget _buildMoreDetailsToggle() {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => setState(() => _showMoreDetails = !_showMoreDetails),
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xFFF1F5F9),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          _showMoreDetails ? 'Thu gọn' : 'Thêm chi tiết',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryColor,
          ),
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
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text(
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
            if (_loadingCategories)
              const Expanded(
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_categoryError != null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Không tải được danh mục',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() {
                            _loadingCategories = true;
                            _categoryError = null;
                          });
                          _loadCategories();
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              )
            else if (categories.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'Chưa có danh mục nào cho loại giao dịch này',
                    style: TextStyle(color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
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
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _onSave(BuildContext context) async {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;

    final transactionType = switch (_selectedTabIndex) {
      0 => 2,
      1 => 1,
      _ => 3,
    };

    // Id ở API là Guid dạng chuỗi — không parse sang int, và ngày giờ để nguyên
    // DateTime vì repository mới nhận đúng kiểu đó.
    final data = {
      'walletId': _selectedWallet!.id,
      'categoryId': _selectedCategory!.id,
      // Tên giao dịch là tên danh mục, KHÔNG phải ghi chú. Trước đây nhét ghi chú vào
      // đây nên danh sách hiện cùng một câu ở cả dòng chính lẫn dòng phụ.
      'description': _selectedCategory?.name ?? 'Giao dịch',
      'amount': amount,
      'transactionType': transactionType,
      'transactionDate': _selectedDate,
      'note': _notesController.text.isEmpty ? null : _notesController.text,
    };

    final navigator = Navigator.of(context);

    setState(() => _saving = true);

    try {
      if (_isEditing) {
        await _transactionCubit.updateTransaction(widget.existing!.id, data);
      } else {
        await _transactionCubit.addTransaction(data);
      }
      if (!mounted) return;

      AppLog.info(_isEditing ? 'Đã cập nhật' : 'Đã lưu giao dịch');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;

      // Giữ nguyên form để người dùng sửa rồi lưu lại, không đóng sheet.
      setState(() => _saving = false);
      AppLog.error('Không lưu được: ${_friendlyError(e)}');
    }
  }

  /// Lỗi từ Dio kèm cả stack và URL; chỉ lấy phần thông điệp server trả về.
  String _friendlyError(Object error) {
    final text = error.toString();
    final match = RegExp(r'"message"\s*:\s*"([^"]+)"').firstMatch(text);
    return match?.group(1) ?? 'lỗi kết nối, thử lại sau.';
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
      // Các icon danh mục hệ thống đang dùng thật.
      'coffee' => Icons.coffee_outlined,
      'handshake' => Icons.handshake_outlined,
      'star' => Icons.star_outline,
      'category' => Icons.category_outlined,
      _ => Icons.category_outlined,
    };
  }

  IconData _getWalletIconForType(int walletType) {
    return switch (walletType) {
      2 => Icons.account_balance,
      3 => Icons.account_balance_wallet,
      4 => Icons.savings_outlined,
      _ => Icons.payments_outlined,
    };
  }
}

class AddTransactionSheet extends StatelessWidget {
  final Transaction? existing;
  final Transaction? template;

  const AddTransactionSheet({this.existing, this.template, super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Container(
      // Cao hết màn hình, chỉ chừa thanh trạng thái để bo góc trên còn nhìn thấy được.
      //
      // Tự đo thay vì nhận chiều cao từ chỗ gọi: ba nơi mở sheet này đều truyền cùng
      // một giá trị rồi nhân với một hằng số, và ai thêm chỗ gọi thứ tư sẽ phải nhớ
      // lại luật đó. Form thêm giao dịch có tới bảy dòng nhập cộng bàn phím số nên
      // chật một chút là phải cuộn.
      height: media.size.height - media.viewPadding.top,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: AddTransactionPage(existing: existing, template: template),
    );
  }
}