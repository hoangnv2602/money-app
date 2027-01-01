import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../wallet/domain/services/wallet_categories.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/finance/debt_balance.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../debt/presentation/pages/person_picker_page.dart';
import '../../../debt/presentation/widgets/same_person_hint.dart';
import '../../../event/domain/entities/event.dart';
import '../../../event/domain/repositories/event_repository.dart';
import '../../../event/presentation/cubit/travel_mode_cubit.dart';
import '../../../event/presentation/widgets/event_picker.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../cubit/transaction_cubit.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../budget/domain/entities/budget.dart';
import '../../../budget/domain/entities/budget_overview.dart';
import '../../../budget/domain/repositories/budget_repository.dart';
import '../../../budget/presentation/budget_label.dart';
import '../widgets/amount_field.dart';
import '../../../category/presentation/widgets/category_avatar.dart';
import '../widgets/amount_keypad.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_photo_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../widgets/photo_widgets.dart';
import '../../domain/services/category_suggester.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/utils/app_log.dart';
import '../../../category/presentation/pages/category_picker_page.dart';
import '../../../../core/widgets/note_editor_page.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../core/widgets/currency_converter_sheet.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../recurring_transaction/domain/entities/recurring_transaction.dart';
import '../../domain/requests/create_transaction_request.dart';
import '../../domain/requests/update_transaction_request.dart';
import '../../../../l10n/app_localizations.dart';

class AddTransactionPage extends StatefulWidget {
  /// Giao dịch đang sửa. Null = tạo mới.
  final Transaction? existing;

  /// Điền sẵn theo một giao dịch cũ nhưng vẫn tạo bản ghi mới (nút "Sao chép").
  final Transaction? template;

  /// Hoá đơn sẽ được trả bằng giao dịch này; form điền sẵn theo nó.
  final RecurringTransaction? bill;

  /// Ảnh đính kèm sẵn, như hoá đơn vừa quét.
  final List<Uint8List> photos;

  /// Tab mở sẵn khi tạo mới.
  final int initialTab;

  static const debtTab = 2;

  const AddTransactionPage({
    super.key,
    this.existing,
    this.template,
    this.bill,
    this.photos = const [],
    this.initialTab = 0,
  });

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

  /// Người vay/cho vay và ngày hẹn trả, chỉ dùng cho khoản vay/nợ.
  String _person = '';
  List<String> _people = const [];
  DateTime? _dueDate;

  /// Một năm gần nhất, để đoán danh mục.
  List<Transaction> _history = const [];

  bool _excludeFromReport = false;

  List<Event> _events = const [];

  /// Sự kiện sẽ gắn; [_eventTouched] = người dùng tự chọn hoặc tự bỏ, không đoán nữa.
  Event? _event;
  bool _eventTouched = false;

  /// Ảnh đang có trên form. [id] null = vừa chọn, chưa lưu.
  List<({String? id, Future<Uint8List> bytes})> _photos = const [];
  final List<String> _removedPhotoIds = [];

  /// Mở sẵn khi có gì đó trong phần này, để không lưu một thứ người dùng không thấy.
  bool _showDetails = false;

  /// Danh mục lấy từ API. Trước đây là 15 danh mục cứng với id '1'..'15' — gửi lên
  /// server là hỏng vì id thật là Guid, nên nút Lưu chưa bao giờ chạy được.
  List<Category> _categories = [];
  bool _loadingCategories = true;
  String? _categoryError;

  /// Ngân sách có kỳ chứa ngày đang chọn, cho dòng "còn lại sau khoản này".
  List<Budget> _budgets = const [];

  /// Những gì đã có trên form lúc mở, để biết người dùng có nhập gì thêm không.
  late Object _initialInput;
  String? _initialCategoryId;
  bool _walletPicked = false;

  /// Giữ nguyên qua các lần bấm Lưu: lần đầu hỏng giữa chừng thì lần sau không thành khoản thứ hai.
  final String _newId = const Uuid().v4();

  /// Đang gửi lên server; chặn bấm Lưu hai lần thành hai giao dịch.
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadPeople();
    _transactionCubit = sl<TransactionCubit>();
    _walletCubit = sl<WalletCubit>()..loadWallets();
    _tabController = TabController(length: 3, vsync: this);

    final source = _source;
    if (source != null) {
      _prefill(source);
    } else {
      _selectedTabIndex = _tabController.index = widget.initialTab;
    }
    _initialInput = _input;
    _photos = [for (final bytes in widget.photos) (id: null, bytes: Future.value(bytes))];
    if (_photos.isNotEmpty) _showDetails = true;

    _tabController.addListener(_onTabChanged);
    _loadCategories();
    _loadBudgets();
    _loadEvents();
    _loadHistory();
    _loadPhotos();
  }

  /// Bản ghi mà form điền sẵn theo.
  late final Transaction? _source = widget.existing ?? widget.template ?? _fromBill();

  Transaction? _fromBill() {
    final bill = widget.bill;
    if (bill == null) return null;
    return Transaction(
      id: '',
      walletId: bill.walletId,
      categoryId: bill.categoryId,
      description: bill.description,
      amount: bill.amount,
      type: TransactionType.expense,
      transactionDate: DateTime.now(),
      note: bill.description,
      createdAt: DateTime.now(),
    );
  }

  Future<void> _loadPhotos() async {
    final id = widget.existing?.id;
    if (id == null) return;

    final repository = sl<TransactionPhotoRepository>();
    final ids = await repository.idsOf(id);
    if (!mounted || ids.isEmpty) return;
    setState(() {
      _photos = [for (final photo in ids) (id: photo, bytes: repository.load(id, photo)), ..._photos];
      _showDetails = true;
    });
  }

  Future<void> _addPhotos() async {
    final picked = await pickPhotos(
      context,
      limit: TransactionPhotoRepository.maxPhotos - _photos.length,
    );
    if (picked.isEmpty || !mounted) return;
    setState(() => _photos = [
          ..._photos,
          for (final bytes in picked) (id: null, bytes: Future.value(bytes)),
        ]);
  }

  void _removePhoto(int index) => setState(() {
        if (_photos[index].id case final id?) _removedPhotoIds.add(id);
        _photos = [..._photos]..removeAt(index);
      });

  Future<void> _savePhotos(String transactionId) async {
    final repository = sl<TransactionPhotoRepository>();
    for (final id in _removedPhotoIds) {
      await repository.remove(transactionId, id);
    }
    for (final photo in _photos.where((p) => p.id == null)) {
      await repository.add(transactionId, await photo.bytes);
    }
  }

  Future<void> _loadHistory() async {
    try {
      final now = DateTime.now();
      final history = await sl<TransactionRepository>()
          .getTransactions(startDate: DateTime(now.year - 1, now.month, now.day));
      if (mounted) setState(() => _history = history);
    } catch (_) {
      // Chỉ để gợi ý.
    }
  }

  Category? get _suggestedCategory {
    final wallet = _selectedWallet;
    if (_selectedCategory != null || wallet == null) return null;

    return CategorySuggester.suggest(
      note: _notesController.text,
      amount: AmountKeypad.evaluate(_amountExpression),
      walletId: wallet.id,
      categories: _usableCategories.where((c) => _tabOf(c.type) == _selectedTabIndex).toList(),
      history: _history,
    );
  }

  static int _tabOf(int categoryType) => switch (categoryType) {
    1 => 1, // thu nhập
    3 || 6 => 2, // vay/nợ — đi vay/thu nợ (3) và trả nợ/cho vay (6) chung một tab
    _ => 0, // chi tiêu
  };

  Widget? _buildSuggestion(AppLocalizations l10n) {
    final category = _suggestedCategory;
    if (category == null) return null;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(68, 0, 16, 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ActionChip(
          backgroundColor: AppTheme.subtleColor,
          side: BorderSide(color: AppTheme.borderColor),
          avatar: Icon(Icons.auto_awesome, size: 16, color: AppTheme.primaryColor),
          label: Text(l10n.suggestedCategory(category.label)),
          onPressed: () => setState(() => _selectedCategory = category),
        ),
      ),
    );
  }

  Future<void> _loadEvents() async {
    try {
      final active = _isEditing ? null : await sl<TravelModeCubit>().activeEvent();
      final events = await sl<EventRepository>().getLocalEvents();
      if (!mounted) return;

      final sourceId = (widget.existing ?? widget.template)?.eventId;
      setState(() {
        _events = events;
        if (_eventTouched) return;
        _event = sourceId == null ? active : events.where((e) => e.id == sourceId).firstOrNull;
        if (_event != null) _showDetails = true;
      });
    } catch (e) {
      // Không gắn được sự kiện thì vẫn phải ghi được giao dịch.
      AppLog.error('Không đọc được sự kiện', e);
    }
  }

  /// Sự kiện dùng được với ví đang chọn. Ví người khác chia sẻ thì không: sự kiện là của mình,
  /// chủ ví không nhìn thấy nó.
  Event? get _usableEvent {
    final wallet = _selectedWallet;
    final event = _event;
    return event != null && wallet != null && !wallet.isShared && event.accepts(wallet.id)
        ? event
        : null;
  }

  /// Null = giữ nguyên trên server. Máy chưa tải được sự kiện cũ thì không được coi là đã bỏ.
  String? get _eventIdForUpdate {
    final unknown = !_eventTouched && _event == null;
    return unknown ? null : _usableEvent?.id ?? UpdateTransactionRequest.clearEvent;
  }

  Future<void> _pickEvent() async {
    final now = DateTime.now();
    final wallet = _selectedWallet;
    final picked = await showEventPicker(
      context,
      events: _events
          .where((e) => (wallet == null || e.accepts(wallet.id)) &&
              (!e.isFinished(now) || !e.isFinished(_selectedDate)))
          .toList(),
      selected: _event,
    );
    if (picked == null || !mounted) return;

    setState(() {
      if (!_events.any((e) => e.id == picked.id)) _events = [picked, ..._events];
      _event = picked;
      _eventTouched = true;
    });
  }

  Future<void> _loadBudgets() async {
    final date = _selectedDate;
    try {
      final budgets = await sl<BudgetRepository>().getBudgetsInRange(
        date,
        date,
      );
      // Bấm lùi ngày liên tục thì lượt cũ có thể về sau lượt mới.
      if (mounted && date == _selectedDate) setState(() => _budgets = budgets);
    } catch (_) {
      // Chỉ là gợi ý, không được chặn việc ghi giao dịch.
    }
  }

  void _setDate(DateTime date) {
    setState(() => _selectedDate = date);
    _loadBudgets();
  }

  bool get _isEditing => widget.existing != null;

  Object get _input => (
    _amountExpression,
    _notesController.text,
    _person,
    _dueDate,
    _selectedDate,
    _excludeFromReport,
    _eventTouched,
  );

  bool get _photosChanged => _removedPhotoIds.isNotEmpty || _photos.any((p) => p.id == null);

  bool get _hasUnsavedInput =>
      _photosChanged ||
      _walletPicked ||
      _input != _initialInput ||
      _selectedCategory?.id != _initialCategoryId;

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);

    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _isEditing ? l10n.discardChangesTitle : l10n.discardTransactionTitle,
        ),
        content: Text(l10n.discardInputMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.discard,
              style: const TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
    if (discard == true && mounted) navigator.pop();
  }

  /// Điền sẵn từ một giao dịch có sẵn.
  ///
  /// Ví và danh mục phải khớp lại theo id sau khi danh sách tải xong (xem
  /// [_loadCategories] và phần chọn ví), ở đây chỉ đặt những gì không cần chờ mạng.
  void _prefill(Transaction source) {
    _selectedTabIndex = switch (source.type) {
      TransactionType.income => 1,
      TransactionType.debt || TransactionType.debtOut => 2,
      _ => 0,
    };

    _tabController.index = _selectedTabIndex;
    _selectedDate = source.transactionDate;
    _notesController.text = source.note ?? '';

    _person = source.counterparty ?? '';
    _dueDate = source.dueDate;
    _excludeFromReport = source.excludeFromReport;
    _showDetails = _excludeFromReport;

    _amountExpression = source.amount == 0 ? '' : AmountKeypad.plain(source.amount);
    _amountController.text = _amountExpression;

    // Số tiền đã có sẵn nên không cần bật bàn phím lên che mất phần còn lại.
    _keypadOpen = source.amount == 0;
  }

  /// Danh mục dùng được với ví đang chọn: mỗi ví theo bộ danh mục của chủ nó.
  List<Category> get _usableCategories {
    final wallet = _selectedWallet;
    final owned = wallet != null && wallet.isShared
        ? _categories.ofWalletOwner(wallet.customerId)
        : _categories.mine;
    return owned.usableIn(wallet, keep: _initialCategoryId);
  }

  void _selectWallet(Wallet wallet) => setState(() {
    _selectedWallet = wallet;
    _dropUnusableCategory();
  });

  void _dropUnusableCategory() {
    final category = _selectedCategory;
    if (category == null || _selectedWallet == null) return;
    if (!_usableCategories.any((c) => c.id == category.id)) {
      _selectedCategory = null;
    }
  }

  /// Ví chọn được. Giao dịch trong ví dùng chung thì ở yên trong ví đó: chuyển nó sang ví
  /// của người khác là đổi chủ một khoản tiền.
  List<Wallet> _walletOptions(WalletState state) {
    if (state is! WalletLoaded) return const [];

    final existing = widget.existing;
    if (existing == null) {
      return [
        ...state.wallets,
        ...state.sharedWallets.where((w) => w.canWrite),
      ];
    }
    final shared = state.sharedWallets
        .where((w) => w.id == existing.walletId)
        .toList();
    if (shared.isNotEmpty) return shared;

    // Sửa giao dịch cũ của ví đã lưu trữ thì ví đó vẫn phải nằm trong danh sách.
    return [
      ...state.wallets,
      ...state.archivedWallets.where((w) => w.id == existing.walletId),
    ];
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (!mounted) return;

      final source = _source;

      setState(() {
        _categories = categories;
        _loadingCategories = false;

        // Danh mục của giao dịch đang sửa chỉ khớp lại được sau khi danh sách về.
        if (source?.categoryId != null) {
          _selectedCategory = categories
              .where((c) => c.id == source!.categoryId)
              .firstOrNull;
          _initialCategoryId = _selectedCategory?.id;
        }
        _dropUnusableCategory();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _categoryError = AppException.from(e).message;
        _loadingCategories = false;
      });
    }
  }

  /// Chỉ đồng bộ chỉ số tab. Xoá danh mục cũ khi người dùng **tự tay** đổi loại giao
  /// dịch là việc của chỗ bấm tab (_buildTabBar) — chỗ đó biết chắc là người dùng đổi
  /// loại. Nếu xoá luôn ở đây thì lượt đồng bộ tab sau khi chọn danh mục ở màn hình
  /// chọn danh mục (đổi tab để khớp loại của danh mục vừa chọn) sẽ xoá luôn danh mục
  /// vừa chọn ngay sau khi gán.
  void _onTabChanged() {
    setState(() {
      _selectedTabIndex = _tabController.index;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Việc đầu tiên còn thiếu để lưu được; null là đã đủ.
  String? _missing(AppLocalizations l10n) {
    final amount = double.tryParse(_amountController.text) ?? 0;

    if (amount < 0) return l10n.missingPositiveAmount;
    if (amount == 0) return l10n.missingAmount;
    if (_selectedCategory == null) return l10n.missingCategory;
    if (_selectedWallet == null) return l10n.missingWallet;
    // Sổ nợ gom theo tên người: không có tên thì khoản này không hiện ở đó.
    if (_isDebt && _person.trim().isEmpty) return l10n.missingDebtPerson;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
          return PopScope(
            canPop: !_hasUnsavedInput,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && !_saving) _confirmDiscard();
            },
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // Chữ "Huỷ" thay cho dấu X: rõ nghĩa hơn, và cân với
                                // nút "Lưu" ở cuối màn hình.
                                SizedBox(
                                  width: 92,
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: TextButton(
                                      onPressed: () => Navigator.maybePop(context),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppTheme.textSecondary,
                                        textStyle: const TextStyle(fontSize: 15),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(l10n.cancel),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    _isEditing
                                        ? l10n.editTransaction
                                        : l10n.addTransaction,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 92),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Sửa giao dịch thì không cho đổi loại (thu/chi/vay-nợ)
                              // qua tab ở đây nữa — chỉ đổi được bằng cách chọn lại
                              // danh mục thuộc loại khác (xem _showCategoryPicker),
                              // vì danh mục mới là nguồn xác định loại thật khi lưu
                              // (_onSave đọc `_selectedCategory!.type`, không đọc tab).
                              if (!_isEditing) _buildTabBar(l10n),
                              _buildAmountInput(l10n),
                              ?_buildFrequentCategories(),
                              _buildCategoryRow(l10n),
                              ?_buildSuggestion(l10n),
                              _buildWalletSelector(l10n),
                              _buildDatePicker(l10n),
                              if (_isFuture) _buildFutureHint(l10n),
                              if (_isDebt) ..._buildDebtFields(l10n),
                              _buildNotesInput(l10n),
                              ?_buildBudgetHint(l10n),
                              ..._buildDetails(l10n),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                      if (!_keypadOpen || !AmountKeypad.coversSaveBar(context))
                        _buildSaveButton(),
                      // Bàn phím số nằm dưới nút Lưu, giống bàn phím hệ thống trồi lên.
                      if (_keypadOpen)
                        AmountKeypad(
                          expression: _amountExpression,
                          currency: _currency,
                          onChanged: _onAmountChanged,
                          onDone: _onAmountDone,
                        ),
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

  Widget _buildTabBar(AppLocalizations l10n) {
    final labels = [l10n.tabExpense, l10n.tabIncome, l10n.tabDebt];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.subtleColor,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : Colors.transparent,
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

  Widget _buildWalletSelector(AppLocalizations l10n) {
    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) {
        final walletList = _walletOptions(state);
        final locked = _isEditing && (_selectedWallet?.isShared ?? false);

        // Chọn sẵn ví mặc định ngay khi danh sách ví về, đỡ một thao tác cho người dùng.
        // Đang sửa thì phải là đúng ví của giao dịch đó, không phải ví mặc định.
        if (_selectedWallet == null && walletList.isNotEmpty) {
          final sourceWalletId = _source?.walletId;

          final preferred = walletList.firstWhere(
            (w) =>
                sourceWalletId == null ? w.isDefault : w.id == sourceWalletId,
            orElse: () => walletList.first,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _selectedWallet == null) {
              _selectWallet(preferred);
            }
          });
        }

        return FormFieldRow(
          icon: Icons.account_balance_wallet,
          label: l10n.account,
          value: _selectedWallet?.name ?? l10n.chooseAccount,
          valueColor: _selectedWallet == null ? AppTheme.textSecondary : null,
          onTap: locked ? null : () => _pickWallet(walletList),
        );
      },
    );
  }

  Widget _buildAmountInput(AppLocalizations l10n) {
    return AmountField(
      prominent: true,
      label: l10n.amount,
      expression: _amountExpression,
      currency: _selectedWallet?.currency ?? FinanceService.defaultCurrency,
      isOpen: _keypadOpen,
      onTap: () => setState(() => _keypadOpen = true),
      onClear: () => setState(() {
        _amountExpression = '';
        _amountController.text = '';
      }),
      onConvertTap: () => _convertCurrency(),
    );
  }

  /// Trợ giúp nhập liệu: nhập số bằng loại tiền khác rồi điền số đã quy đổi vào ô Số
  /// tiền — người dùng vẫn sửa lại được sau đó. Không tự tính lại số dư/tổng, xem
  /// [showCurrencyConverterSheet].
  Future<void> _convertCurrency() async {
    final converted = await showCurrencyConverterSheet(
      context: context,
      targetCurrency: _selectedWallet?.currency ?? FinanceService.defaultCurrency,
    );

    if (converted != null) {
      setState(() {
        _amountExpression = AmountKeypad.plain(converted, currency: _currency);
        _amountController.text = _amountExpression;
      });
    }
  }

  /// Bấm XONG: rút gọn phép tính thành kết quả rồi đóng bàn phím.
  ///
  /// Giữ nguyên "45,000+5,000" trên màn hình sau khi đã xong thì người dùng không biết
  /// cuối cùng mình ghi bao nhiêu.
  void _onAmountDone() {
    setState(() {
      _amountExpression = AmountKeypad.resolve(
        _amountExpression,
        currency: _currency,
      );
      _amountController.text = _amountExpression;
      _keypadOpen = false;
    });
  }

  String? get _currency => _selectedWallet?.currency;

  void _onAmountChanged(String expression) {
    setState(() {
      _amountExpression = expression;
      // Giữ controller đồng bộ để phần lưu và _missing không phải biết gì về bàn phím.
      _amountController.text = AmountKeypad.plain(
        AmountKeypad.evaluate(expression),
        currency: _currency,
      );
    });
  }

  /// Danh mục hay dùng nhất, chạm một cái là chọn: đa số khoản chi hằng ngày chỉ xoay quanh
  /// vài danh mục, mở cả màn chọn cho mỗi ly cà phê là thừa.
  Widget? _buildFrequentCategories() {
    if (_selectedCategory != null) return null;

    final counts = <String, int>{};
    for (final tx in _history) {
      if (tx.categoryId case final id?) counts[id] = (counts[id] ?? 0) + 1;
    }
    final frequent = _usableCategories
        .where((c) => c.isActive && _tabOf(c.type) == _selectedTabIndex && counts[c.id] != null)
        .toList()
      ..sort((a, b) => counts[b.id]!.compareTo(counts[a.id]!));
    if (frequent.isEmpty) return null;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          for (final (index, category) in frequent.take(8).indexed) ...[
            if (index > 0) const SizedBox(width: 8),
            Semantics(
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _selectedCategory = category),
                child: Container(
                  height: 40,
                  padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 14, 0),
                  decoration: BoxDecoration(
                    color: parseCategoryColor(category.color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CategoryAvatar(category: category, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        category.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryRow(AppLocalizations l10n) {
    final category = _selectedCategory;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: _showCategoryPicker,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (category == null)
                const LeadingIconChip(icon: Icons.category_outlined)
              else
                CategoryAvatar(category: category),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category?.label ?? l10n.chooseCategory,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: category == null
                        ? FontWeight.normal
                        : FontWeight.w600,
                    color: category == null
                        ? AppTheme.textSecondary
                        : AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  /// "Ngân sách Ăn uống còn X, sau khoản này còn Y".
  Widget? _buildBudgetHint(AppLocalizations l10n) {
    final category = _selectedCategory;
    final wallet = _selectedWallet;
    final amount = AmountKeypad.evaluate(_amountExpression);
    // Ngân sách của mình không tính tiền tiêu từ ví người khác.
    if (category == null ||
        category.type != 2 ||
        wallet == null ||
        wallet.isShared ||
        _excludeFromReport ||
        amount <= 0) {
      return null;
    }

    // Khoản ghi cho tương lai chưa bị trừ vào ngân sách, nói "sau khoản này còn" là sai.
    if (_selectedDate.isAfter(DateTime.now())) return null;

    final budget = BudgetOverview.affectedBy(
      _budgets,
      categoryId: category.id,
      parentCategoryId: category.parentCategoryId,
      walletId: wallet.id,
      currency: wallet.currency,
      date: _selectedDate,
    );
    if (budget == null) return null;

    // Đang sửa thì khoản cũ đã nằm trong số đã chi: trả nó lại trước khi trừ khoản mới,
    // không thì bị tính hai lần. Khoản cũ có thể thuộc ngân sách khác, lúc đó để yên.
    final left = budget.remainingAmount + _alreadyCountedIn(budget);
    final after = left - amount;
    String money(double value) =>
        AppMoneyFormat.currency(value, budget.currency);

    final text = left < 0
        ? l10n.budgetAlreadyOver(_budgetName(budget), money(-left))
        : after < 0
        ? l10n.budgetAfterSavingOver(
            _budgetName(budget),
            money(left),
            money(-after),
          )
        : l10n.budgetAfterSaving(
            _budgetName(budget),
            money(left),
            money(after),
          );
    final color = after < 0 ? AppTheme.errorColor : AppTheme.primaryColor;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.pie_chart, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: color, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  String _budgetName(Budget budget) => budgetLabel(
    AppLocalizations.of(context)!,
    budget,
    {for (final c in _categories) c.id: c},
  );

  double _alreadyCountedIn(Budget budget) {
    final existing = widget.existing;
    if (existing == null ||
        existing.type != TransactionType.expense ||
        existing.excludeFromReport ||
        existing.categoryId == null ||
        existing.transactionDate.isAfter(DateTime.now())) {
      return 0;
    }

    final state = _walletCubit.state;
    final currency = state is WalletLoaded
        ? state.ownWallets
              .where((w) => w.id == existing.walletId)
              .firstOrNull
              ?.currency
        : null;
    final counted =
        currency != null &&
        BudgetOverview.affectedBy(
              [budget],
              categoryId: existing.categoryId!,
              parentCategoryId: _categories
                  .where((c) => c.id == existing.categoryId)
                  .firstOrNull
                  ?.parentCategoryId,
              walletId: existing.walletId,
              currency: currency,
              date: existing.transactionDate,
            ) !=
            null;
    return counted ? existing.amount : 0;
  }

  List<Widget> _buildDetails(AppLocalizations l10n) {
    if (!_showDetails) {
      return [
        Center(
          child: TextButton.icon(
            onPressed: () => setState(() => _showDetails = true),
            icon: const Icon(Icons.expand_more, size: 20),
            label: Text(l10n.moreDetails),
          ),
        ),
      ];
    }

    final event = _usableEvent;

    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LeadingIconChip(icon: Icons.photo_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.photos,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    l10n.photosHelp(TransactionPhotoRepository.maxPhotos),
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  PhotoStrip(
                    photos: [for (final photo in _photos) photo.bytes],
                    onRemove: _removePhoto,
                    onAdd: _photos.length < TransactionPhotoRepository.maxPhotos
                        ? _addPhotos
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      if (!(_selectedWallet?.isShared ?? false))
        FormFieldRow(
          icon: Icons.luggage_outlined,
          label: l10n.events,
          value: event?.name ?? l10n.eventNone,
          valueColor: event == null ? AppTheme.textSecondary : null,
          onTap: _pickEvent,
          trailing: event == null
              ? null
              : IconButton(
                  icon: Icon(Icons.close, color: AppTheme.textSecondary),
                  tooltip: l10n.eventNone,
                  onPressed: () => setState(() {
                    _event = null;
                    _eventTouched = true;
                  }),
                ),
        ),
      SwitchListTile(
        value: _excludeFromReport,
        onChanged: (value) => setState(() => _excludeFromReport = value),
        secondary: const LeadingIconChip(icon: Icons.visibility_off_outlined),
        title: Text(
          l10n.excludeFromReport,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          l10n.excludeFromReportHelp,
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ),
    ];
  }

  Widget _buildNotesInput(AppLocalizations l10n) {
    final note = _notesController.text.trim();

    return FormFieldRow(
      icon: Icons.edit_note_outlined,
      label: l10n.note,
      value: note.isEmpty ? l10n.noNoteYet : note,
      valueColor: note.isEmpty ? AppTheme.textSecondary : null,
      onTap: _showNoteEditor,
    );
  }

  /// Mở màn nhập ghi chú.
  ///
  /// Là một trang riêng chứ không gõ thẳng vào dòng: ô tại chỗ chỉ cao hai dòng, và
  /// bàn phím hệ thống trồi lên sẽ tranh chỗ với bàn phím số đang mở cho ô số tiền.
  Future<void> _showNoteEditor() async {
    final saved = await showNoteEditor(
      context,
      initialText: _notesController.text,
    );

    if (saved != null) setState(() => _notesController.text = saved);
  }

  Widget _buildDatePicker(AppLocalizations l10n) {
    final isToday = DateUtils.isSameDay(_selectedDate, DateTime.now());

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
            child: Icon(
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
                  isToday
                      ? '${l10n.todayShort}, ${AppDateFormat.dayMonth(_selectedDate)}'
                      : AppDateFormat.weekdayDate(
                          _selectedDate,
                          Localizations.localeOf(context).languageCode,
                        ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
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

  bool get _isFuture =>
      DateUtils.dateOnly(_selectedDate).isAfter(DateTime.now());

  Widget _buildFutureHint(AppLocalizations l10n) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(68, 0, 16, 8),
    child: Text(
      l10n.futureTransactionHint,
      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
    ),
  );

  bool get _isDebt => switch (_selectedCategory) {
    final category? => TransactionTypeExtension.fromValue(category.type).isDebt,
    null => _selectedTabIndex == AddTransactionPage.debtTab,
  };

  List<Widget> _buildDebtFields(AppLocalizations l10n) => [
    FormFieldRow(
      icon: Icons.person_outline,
      label: l10n.debtPerson,
      value: _person.isEmpty ? l10n.debtPersonHint : _person,
      valueColor: _person.isEmpty ? AppTheme.textSecondary : null,
      onTap: _pickPerson,
    ),
    SamePersonHint(
      person: _person,
      names: _people,
      onPick: (name) => setState(() => _person = name),
    ),
    FormFieldRow(
      icon: Icons.event_outlined,
      label: l10n.debtDueDate,
      value: _dueDate == null
          ? l10n.debtNoDueDate
          : AppDateFormat.date(_dueDate!),
      valueColor: _dueDate == null ? AppTheme.textSecondary : null,
      onTap: _pickDueDate,
      trailing: _dueDate == null
          ? null
          : IconButton(
              icon: Icon(Icons.close, color: AppTheme.textSecondary),
              tooltip: l10n.debtClearDueDate,
              onPressed: () => setState(() => _dueDate = null),
            ),
    ),
  ];

  Future<void> _loadPeople() async {
    try {
      final debts = await sl<FinanceService>().debts();
      if (mounted) setState(() => _people = [for (final debt in debts) debt.name]);
    } catch (_) {
      // Chỉ để gợi ý tên, không có cũng ghi được.
    }
  }

  Future<void> _pickPerson() async {
    final debts = await sl<FinanceService>().debts();
    if (!mounted) return;

    // Một người nợ hai loại tiền thì có hai dòng, gợi ý chỉ cần một tên.
    final names = {for (final d in debts) DebtBalance.keyOf(d.name): d.name};
    final picked = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => PersonPickerPage(
          initialName: _person,
          names: names.values.toList(),
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _person = picked);
  }

  Future<void> _pickDueDate() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  Widget _buildDayStep(IconData icon, int days) {
    // Không cho chọn ngày quá xa ở tương lai thì cũng không cần chặn ở đây: người dùng
    // chủ động ghi trước, sổ giao dịch có hẳn một kỳ "Tương lai" cho việc đó.
    return GestureDetector(
      onTap: () => _setDate(_selectedDate.add(Duration(days: days))),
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

  Widget _buildSaveButton() {
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        final missing = _missing(l10n);
        final canSave = missing == null && !_saving;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.bottomBarDecoration,
          child: SafeArea(
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: canSave ? () => _onSave(context) : null,
                style: ElevatedButton.styleFrom(
                  // Lề dọc mặc định không chừa đủ chỗ cho hai dòng chữ.
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  backgroundColor: canSave
                      ? AppTheme.primaryColor
                      : AppTheme.textSecondary.withValues(alpha: 0.3),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppTheme.textSecondary.withValues(
                    alpha: 0.1,
                  ),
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
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.save,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (missing != null)
                              Text(
                                missing,
                                style: const TextStyle(fontSize: 12),
                              ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickWallet(List<Wallet> walletList) async {
    final picked = await showWalletPicker(
      context: context,
      wallets: walletList,
      selected: _selectedWallet,
    );

    if (picked == null) return;
    if (picked.id != _selectedWallet?.id) _walletPicked = true;
    _selectWallet(picked);
  }

  /// Mở màn chọn danh mục.
  ///
  /// Là một màn hình riêng chứ không phải bottom sheet nữa: danh mục đã lên tới mười
  /// lăm cái chia làm nhiều nhóm, nhét vào nửa màn hình thì phải cuộn trong khung chật
  /// và không có chỗ cho ô tìm kiếm.
  Future<void> _showCategoryPicker() async {
    // Lần nạp trước hỏng thì thử lại ngay lúc người dùng cần, thay vì mở ra một màn
    // hình trống rỗng không nói được vì sao.
    if (_categories.isEmpty && (_categoryError != null || _loadingCategories)) {
      await _loadCategories();
      if (!mounted) return;
    }

    final isShared = _selectedWallet?.isShared ?? false;
    final picked = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: isShared
              // Không có nút tạo mới thì màn chọn hiện cả danh mục đang ẩn.
              ? _usableCategories
                    .where((c) => c.isActive || c.id == _selectedCategory?.id)
                    .toList()
              : _usableCategories,
          selected: _selectedCategory,
          initialTab: _selectedTabIndex,
          // Danh mục mới tạo là của mình, không dùng được trong ví người khác.
          allowCreate: !isShared,
        ),
      ),
    );

    if (picked == null) return;

    // Vừa tạo ngay trong màn chọn thì danh sách ở đây chưa có. Đọc lại thay vì nối vào
    // cuối, để lần mở sau nó nằm đúng thứ tự và đúng dưới danh mục cha.
    var categories = _categories;
    if (!categories.any((c) => c.id == picked.id)) {
      try {
        categories = await sl<CategoryRepository>().getCategories();
      } catch (_) {
        // Không đọc lại được thì vẫn dùng danh mục vừa tạo.
      }
      if (!mounted) return;
      if (!categories.any((c) => c.id == picked.id)) {
        categories = [...categories, picked];
      }
    }

    // Người dùng có thể đổi tab (chi/thu/vay-nợ) ngay bên trong màn chọn danh mục rồi
    // chọn một danh mục khác loại — tab ở ngoài (segmented control + TabController)
    // phải đổi theo, không thì tab ngoài và danh mục đang hiện trên form lệch loại
    // với nhau.
    final tabIndex = _tabOf(picked.type);

    setState(() {
      _categories = categories;
      _selectedCategory = picked;
      _selectedTabIndex = tabIndex;
    });
    _tabController.animateTo(tabIndex);
  }

  void _showDatePicker() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) _setDate(picked);
  }

  Future<void> _onSave(BuildContext context) async {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;

    // Lấy thẳng từ danh mục đã chọn, không suy từ chỉ số tab: tab "Vay/Nợ" giờ gộp cả
    // hai chiều (đi vay/thu nợ = 3, trả nợ/cho vay = 6), suy từ tab sẽ không phân biệt
    // được chiều nào — sai dấu cộng/trừ số dư ví. `_selectedCategory` chắc chắn khác
    // null ở đây vì [_missing] đã kiểm.
    final transactionType = _selectedCategory!.type;

    // Tên giao dịch là tên danh mục, KHÔNG phải ghi chú. Trước đây nhét ghi chú vào
    // đây nên danh sách hiện cùng một câu ở cả dòng chính lẫn dòng phụ.
    final description =
        _selectedCategory?.label ??
        AppLocalizations.of(context)!.navTransactionSingular;
    final note = _notesController.text;

    final navigator = Navigator.of(context);

    setState(() => _saving = true);

    // Sinh ở đây chứ không để repository sinh: ảnh cần biết mình thuộc giao dịch nào.
    final transactionId = widget.existing?.id ?? _newId;

    try {
      if (_isEditing) {
        await _transactionCubit.updateTransaction(
          widget.existing!.id,
          UpdateTransactionRequest(
            walletId: _selectedWallet!.id,
            categoryId: _selectedCategory!.id,
            description: description,
            amount: amount,
            transactionType: transactionType,
            transactionDate: _selectedDate,
            // Gửi cả khi rỗng: null nghĩa là "không đổi", ghi chú cũ sẽ còn nguyên.
            note: note,
            counterparty: _isDebt ? _person : '',
            dueDate:
                (_isDebt ? _dueDate : null) ??
                UpdateTransactionRequest.clearDueDate,
            excludeFromReport: _excludeFromReport,
            eventId: _eventIdForUpdate,
          ),
        );
      } else {
        await _transactionCubit.addTransaction(
          CreateTransactionRequest(
            id: transactionId,
            walletId: _selectedWallet!.id,
            categoryId: _selectedCategory!.id,
            description: description,
            amount: amount,
            transactionType: transactionType,
            transactionDate: _selectedDate,
            note: note.isEmpty ? null : note,
            counterparty: _isDebt && _person.isNotEmpty ? _person : null,
            dueDate: _isDebt ? _dueDate : null,
            excludeFromReport: _excludeFromReport,
            eventId: _usableEvent?.id,
            billId: widget.bill?.id,
            billDueDate: widget.bill?.nextOccurrence,
          ),
        );
      }
      if (_photosChanged) await _savePhotos(transactionId);
      if (!mounted) return;

      AppLog.info(_isEditing ? 'Đã cập nhật' : 'Đã lưu giao dịch');
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;

      // Giữ nguyên form để người dùng sửa rồi lưu lại, không đóng sheet.
      setState(() => _saving = false);
      AppLog.error('Không lưu được: ${AppException.from(e).message}');
    }
  }
}

class AddTransactionSheet extends StatelessWidget {
  final Transaction? existing;
  final Transaction? template;
  final RecurringTransaction? bill;
  final List<Uint8List> photos;

  const AddTransactionSheet({
    this.existing,
    this.template,
    this.bill,
    this.photos = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Cao hết màn hình, chỉ chừa thanh trạng thái để bo góc trên còn nhìn thấy được.
      //
      // Tự đo thay vì nhận chiều cao từ chỗ gọi: ba nơi mở sheet này đều truyền cùng
      // một giá trị rồi nhân với một hằng số, và ai thêm chỗ gọi thứ tư sẽ phải nhớ
      // lại luật đó. Form thêm giao dịch có tới bảy dòng nhập cộng bàn phím số nên
      // chật một chút là phải cuộn.
      height: fullScreenSheetHeight(context),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: AddTransactionPage(
        existing: existing,
        template: template,
        bill: bill,
        photos: photos,
      ),
    );
  }
}
