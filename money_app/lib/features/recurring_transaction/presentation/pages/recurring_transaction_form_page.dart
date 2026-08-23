import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../cubit/recurring_transaction_cubit.dart';
import '../../../transaction/presentation/widgets/amount_field.dart';
import '../../../transaction/presentation/widgets/amount_keypad.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/requests/create_recurring_transaction_request.dart';
import '../../domain/requests/update_recurring_transaction_request.dart';

/// Tạo/sửa quy tắc sinh giao dịch định kỳ (tiền nhà, lương, phí thuê bao...).
///
/// Quy tắc phải đủ ví + danh mục + chu kỳ thì job nền mới sinh được giao dịch,
/// nên form bắt buộc chọn đủ trước khi cho lưu.
class RecurringTransactionFormPage extends StatefulWidget {
  final RecurringTransaction? recurringTransaction;

  const RecurringTransactionFormPage({super.key, this.recurringTransaction});

  @override
  State<RecurringTransactionFormPage> createState() => _RecurringFormPageState();
}

class _RecurringFormPageState extends State<RecurringTransactionFormPage> {
  late final RecurringTransactionCubit _recurringCubit;
  late final WalletCubit _walletCubit;

  final _descriptionController = TextEditingController();

  /// Biểu thức đang gõ cho ô "Số tiền" — xem [AmountKeypad.expression].
  String _amountExpression = '';
  bool _amountKeypadOpen = false;

  /// 1 = thu nhập, 2 = chi tiêu, 3 = vay/nợ — khớp TransactionType của API.
  int _transactionType = 2;

  Wallet? _wallet;
  Category? _category;
  RecurringFrequency _frequency = RecurringFrequency.monthly;
  int? _dayOfMonth;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  List<Category> _categories = [];
  bool _loadingCategories = true;
  bool _saving = false;

  bool get isEditing => widget.recurringTransaction != null;

  @override
  void initState() {
    super.initState();
    _recurringCubit = sl<RecurringTransactionCubit>();
    _walletCubit = sl<WalletCubit>()..loadWallets();
    _loadCategories();

    final existing = widget.recurringTransaction;
    if (existing != null) {
      _descriptionController.text = existing.description;
      _amountExpression = existing.amount.toStringAsFixed(0);
      _transactionType = existing.transactionType;
      _frequency = existing.frequency;
      _dayOfMonth = existing.dayOfMonth;
      _startDate = existing.nextOccurrence;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _recurringCubit.close();
    _walletCubit.close();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (!mounted) return;

      setState(() {
        _categories = categories;
        _loadingCategories = false;

        // Sửa quy tắc cũ: khớp lại danh mục đã chọn từ id server trả về.
        final existing = widget.recurringTransaction;
        if (existing != null) {
          _category =
              categories.where((c) => c.id == existing.categoryId).firstOrNull;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCategories = false);
    }
  }

  List<Category> get _currentCategories =>
      _categories.where((c) => c.type == _transactionType).toList();

  double get _amount => AmountKeypad.evaluate(_amountExpression);

  bool get _canSave =>
      !_saving &&
      _amount > 0 &&
      _wallet != null &&
      _category != null &&
      _descriptionController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RecurringTransactionCubit>.value(value: _recurringCubit),
        BlocProvider<WalletCubit>.value(value: _walletCubit),
      ],
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            isEditing ? 'Sửa giao dịch định kỳ' : 'Giao dịch định kỳ',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(child: _buildForm()),
            _buildSaveBar(context),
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

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTypeSelector(),
          const SizedBox(height: 16),
          _buildCard([
            AmountField(
              label: 'Số tiền',
              expression: _amountExpression,
              currency: _wallet?.currency ?? 'VND',
              isOpen: _amountKeypadOpen,
              onTap: () => setState(() => _amountKeypadOpen = true),
              onClear: () => setState(() => _amountExpression = ''),
            ),
            const Divider(height: 1, indent: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _descriptionController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nội dung',
                  hintText: 'Tiền nhà hàng tháng',
                  border: InputBorder.none,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _buildCard([
            _buildWalletTile(),
            const Divider(height: 1, indent: 16),
            _buildCategoryTile(),
          ]),
          const SizedBox(height: 16),
          _buildCard([
            _buildFrequencyTile(),
            if (_frequency.isMonthBased) ...[
              const Divider(height: 1, indent: 16),
              _buildDayOfMonthTile(),
            ],
            const Divider(height: 1, indent: 16),
            ListTile(
              title: const Text('Bắt đầu từ'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(_startDate)),
              trailing: const Icon(Icons.calendar_today_outlined, size: 18),
              onTap: () => _pickDate(isStart: true),
            ),
            const Divider(height: 1, indent: 16),
            ListTile(
              title: const Text('Kết thúc'),
              subtitle: Text(_endDate == null
                  ? 'Không giới hạn'
                  : DateFormat('dd/MM/yyyy').format(_endDate!)),
              trailing: _endDate == null
                  ? const Icon(Icons.calendar_today_outlined, size: 18)
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _endDate = null),
                    ),
              onTap: () => _pickDate(isStart: false),
            ),
          ]),
          const SizedBox(height: 16),
          _buildSummary(),
        ],
      ),
    );
  }

  /// Câu tóm tắt bằng lời để người dùng kiểm lại quy tắc trước khi lưu.
  Widget _buildSummary() {
    if (!_canSave) return const SizedBox.shrink();

    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);
    final anchor =
        _frequency.isMonthBased ? ' vào ngày ${_dayOfMonth ?? _startDate.day}' : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${_frequency.label}$anchor, tự ghi ${format.format(_amount)} đ '
        '(${_category!.name}) vào ví ${_wallet!.name}.',
        style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
      ),
    );
  }

  Widget _buildTypeSelector() {
    const types = [(2, 'Chi tiêu'), (1, 'Thu nhập'), (3, 'Vay/Nợ')];

    return Row(
      children: [
        for (final (value, label) in types)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: _transactionType == value,
              onSelected: (_) => setState(() {
                _transactionType = value;
                // Danh mục cũ thuộc loại khác thì không còn hợp lệ.
                _category = null;
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildWalletTile() {
    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) {
        final wallets = state is WalletLoaded ? state.wallets : <Wallet>[];

        // Chọn sẵn ví mặc định: giao dịch sinh ra buộc phải rơi vào một ví cụ thể.
        if (_wallet == null && wallets.isNotEmpty) {
          final preferred = wallets.firstWhere(
            (w) => w.isDefault,
            orElse: () => wallets.first,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _wallet == null) setState(() => _wallet = preferred);
          });
        }

        return ListTile(
          leading: const Icon(Icons.account_balance_wallet_outlined,
              color: AppTheme.textSecondary),
          title: const Text('Ví'),
          subtitle: Text(_wallet?.name ?? 'Chọn ví'),
          trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          onTap: () => _pickWallet(wallets),
        );
      },
    );
  }

  Widget _buildCategoryTile() {
    return ListTile(
      leading: const Icon(Icons.category_outlined, color: AppTheme.textSecondary),
      title: const Text('Danh mục'),
      subtitle: Text(
        _category?.name ?? (_loadingCategories ? 'Đang tải...' : 'Chọn danh mục'),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      onTap: _loadingCategories ? null : _pickCategory,
    );
  }

  Widget _buildFrequencyTile() {
    return ListTile(
      leading: const Icon(Icons.repeat, color: AppTheme.textSecondary),
      title: const Text('Lặp lại'),
      subtitle: Text(_frequency.label),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      onTap: _pickFrequency,
    );
  }

  Widget _buildDayOfMonthTile() {
    return ListTile(
      leading: const Icon(Icons.event_repeat, color: AppTheme.textSecondary),
      title: const Text('Ngày trong tháng'),
      subtitle: Text(_dayOfMonth == null
          ? 'Theo ngày bắt đầu (${_startDate.day})'
          : 'Ngày $_dayOfMonth'),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      onTap: _pickDayOfMonth,
    );
  }

  Widget _buildSaveBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _canSave ? () => _onSave(context) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                : Text(
                    isEditing ? 'Cập nhật' : 'Tạo quy tắc',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickWallet(List<Wallet> wallets) async {
    final format = NumberFormat.currency(symbol: '', decimalDigits: 0);

    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: wallets
              .map((w) => ListTile(
                    title: Text(w.name),
                    subtitle: Text(
                      '${format.format(w.balance)} '
                      '${w.currency == 'VND' ? 'đ' : w.currency}',
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() => _wallet = w);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  Future<void> _pickCategory() async {
    final categories = _currentCategories;

    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: categories.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Chưa có danh mục nào cho loại giao dịch này',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              )
            : ListView(
                shrinkWrap: true,
                children: categories
                    .map((c) => ListTile(
                          title: Text(c.name),
                          onTap: () {
                            Navigator.pop(ctx);
                            setState(() => _category = c);
                          },
                        ))
                    .toList(),
              ),
      ),
    );
  }

  Future<void> _pickFrequency() async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: RecurringFrequency.values
              .map((f) => ListTile(
                    title: Text(f.label),
                    trailing: f == _frequency
                        ? const Icon(Icons.check, color: AppTheme.primaryColor)
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _frequency = f;
                        if (!f.isMonthBased) _dayOfMonth = null;
                      });
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  Future<void> _pickDayOfMonth() async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: GridView.count(
          shrinkWrap: true,
          crossAxisCount: 7,
          padding: const EdgeInsets.all(12),
          children: [
            for (var day = 1; day <= 31; day++)
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _dayOfMonth = day);
                },
                child: Center(
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontWeight:
                          _dayOfMonth == day ? FontWeight.bold : FontWeight.normal,
                      color: _dayOfMonth == day
                          ? AppTheme.primaryColor
                          : AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: isStart ? _startDate : (_endDate ?? _startDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _onSave(BuildContext context) async {
    final navigator = Navigator.of(context);

    setState(() => _saving = true);

    final description = _descriptionController.text.trim();
    final dayOfMonth =
        _frequency.isMonthBased ? (_dayOfMonth ?? _startDate.day) : null;

    try {
      if (isEditing) {
        // API chỉ cho sửa các trường này; đổi ví/danh mục thì xoá rồi tạo lại.
        await _recurringCubit.updateRecurringTransaction(
          widget.recurringTransaction!.id,
          UpdateRecurringTransactionRequest(
            description: description,
            amount: _amount,
            frequency: _frequency.value,
            dayOfMonth: dayOfMonth,
          ),
        );
      } else {
        await _recurringCubit
            .createRecurringTransaction(CreateRecurringTransactionRequest(
          walletId: _wallet!.id,
          categoryId: _category!.id,
          description: description,
          amount: _amount,
          transactionType: _transactionType,
          frequency: _frequency.value,
          dayOfMonth: dayOfMonth,
          startDate: _startDate.toUtc(),
          endDate: _endDate?.toUtc(),
        ));
      }

      if (!mounted) return;
      AppLog.info(isEditing ? 'Đã cập nhật' : 'Đã tạo quy tắc định kỳ');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppLog.error('Không lưu được: ${AppException.from(e).message}');
    }
  }

}
