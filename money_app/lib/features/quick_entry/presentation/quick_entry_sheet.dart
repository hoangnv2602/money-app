import 'package:flutter/material.dart';

import '../../../core/widgets/app_icon_tile.dart';
import '../../../core/settings/date_format_cubit.dart';
import '../../../core/finance/finance_service.dart';
import '../../../core/widgets/sheet_header.dart';
import '../../wallet/domain/services/wallet_categories.dart';
import '../../../core/di/injection.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/exchange_rate/exchange_rate_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../debt/presentation/widgets/same_person_hint.dart';
import '../../event/domain/entities/event.dart';
import '../../event/presentation/cubit/travel_mode_cubit.dart';
import '../../../core/utils/app_date_format.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/device_currency.dart';
import '../../../core/utils/app_money_format.dart';
import '../../../core/widgets/form_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/wallet_picker.dart';
import '../../../l10n/app_localizations.dart';
import '../../category/domain/entities/category.dart';
import '../../category/domain/repositories/category_repository.dart';
import '../../category/presentation/pages/category_picker_page.dart';
import '../../transaction/domain/entities/transaction.dart';
import '../../transaction/domain/repositories/transaction_repository.dart';
import '../../transaction/domain/requests/create_transaction_request.dart';
import '../../wallet/domain/entities/wallet.dart';
import '../../wallet/domain/repositories/wallet_repository.dart';
import '../domain/category_guesser.dart';
import '../domain/quick_entry.dart';
import '../domain/quick_entry_parser.dart';
import '../domain/quick_entry_wallet.dart';
import '../../../core/utils/vietnamese_text.dart';
import '../../../core/utils/category_icon_set.dart';

/// Kết quả khi đóng bảng ghi nhanh.
sealed class QuickEntryResult {
  const QuickEntryResult();
}

class QuickEntrySaved extends QuickEntryResult {
  const QuickEntrySaved();
}

/// Người dùng muốn sửa thêm: mở form đầy đủ với những gì đã đọc được.
class QuickEntryEditMore extends QuickEntryResult {
  final Transaction draft;

  const QuickEntryEditMore(this.draft);
}

Future<QuickEntryResult?> showQuickEntrySheet(BuildContext context) =>
    showModalBottomSheet<QuickEntryResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const QuickEntrySheet(),
    );

/// Gõ một câu như "cà phê 35k", app đọc ra số tiền, danh mục, ngày rồi lưu.
///
/// Luôn hiện những gì đã hiểu trước khi lưu: đoán sai mà lưu thẳng thì người dùng chỉ phát
/// hiện khi báo cáo cuối tháng lệch.
class QuickEntrySheet extends StatefulWidget {
  const QuickEntrySheet({super.key});

  @override
  State<QuickEntrySheet> createState() => _QuickEntrySheetState();
}

class _QuickEntrySheetState extends State<QuickEntrySheet> {
  final _controller = TextEditingController();

  List<Category> _categories = const [];
  List<Transaction> _history = const [];
  List<Wallet> _wallets = const [];

  /// Sự kiện đang bật chế độ du lịch.
  Event? _trip;

  List<String> _people = const [];

  /// Tên trong câu → tên đã có trong sổ nợ mà người dùng chọn dùng thay.
  final Map<String, String> _samePerson = {};

  /// Người dùng tự chọn thì thắng phần đoán.
  Category? _pickedCategory;
  Wallet? _pickedWallet;

  final Map<(String, String), double> _rates = {};
  final Map<(String, String), String> _rateErrors = {};
  final Set<(String, String)> _askedRates = {};

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final wallets = await sl<WalletRepository>().getWallets();
      final categories = await sl<CategoryRepository>().getCategories();
      final trip = await sl<TravelModeCubit>().activeEvent();
      if (!mounted) return;
      setState(() {
        _trip = trip;
        // Ví người khác chia sẻ ghi ở form đầy đủ, trừ ví của chuyến đi đang bật.
        _wallets = wallets
            .where((w) => w.isShared ? w.canWrite && w.id == trip?.walletId : w.isActive)
            .toList();
        _categories = categories;
      });
      _ensureRate();
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
      return;
    }

    try {
      final debts = await sl<FinanceService>().debts();
      if (mounted) setState(() => _people = [for (final debt in debts) debt.name]);
    } catch (_) {
      // Chỉ để gợi ý tên, không có cũng ghi được.
    }

    try {
      final now = DateTime.now();
      final history = await sl<TransactionRepository>()
          .getTransactions(startDate: DateTime(now.year - 1, now.month, now.day));
      if (mounted) setState(() => _history = history);
    } catch (_) {
      // Chỉ để đoán danh mục tốt hơn, không có cũng ghi được.
    }
  }

  /// Câu đã đọc, ví sẽ ghi vào, và loại tiền cần quy đổi (null = đúng tiền của ví).
  ({QuickEntry entry, Wallet? wallet, String? from}) get _reading {
    // "Cà phê 35k momo"
    final mentioned = _wallets
        .where((w) => VietnameseText.containsPhrase(_controller.text, w.name))
        .toList()
      ..sort((a, b) => b.name.length.compareTo(a.name.length));
    final chosen = _pickedWallet ?? mentioned.firstOrNull;
    final current = chosen ??
        _wallets.where((w) => w.id == _trip?.walletId).firstOrNull ??
        _wallets.where((w) => w.isDefault).firstOrNull ??
        _wallets.firstOrNull;

    final entry = QuickEntryParser.parse(
      _controller.text,
      now: DateTime.now(),
      currency: current?.currency ?? FinanceService.defaultCurrency,
      monthFirst: sl<DateFormatCubit>().state == AppDatePattern.mdySlash,
    );
    if (current == null) return (entry: entry, wallet: null, from: null);

    final target = walletForCurrency(
      entry.currencies,
      current: current,
      wallets: _wallets,
      keep: chosen != null,
      home: DeviceCurrency.code,
    );
    return (entry: entry, wallet: target.wallet, from: target.from);
  }

  Wallet? get _wallet => _reading.wallet;

  QuickEntry get _entry => _reading.entry;

  /// Số tiền theo loại tiền của ví. Null khi còn chờ tỉ giá: lưu "40 €" thành 40 đ là sai hàng chục nghìn lần.
  double? get _amount {
    final (:entry, :wallet, :from) = _reading;
    if (from == null || wallet == null) return entry.amount;

    final rate = _rates[(from, wallet.currency)];
    if (rate == null) return null;
    final converted = entry.amount * rate;
    return wallet.currency == 'VND'
        ? converted.roundToDouble()
        : (converted * 100).roundToDouble() / 100;
  }

  /// Tỉ giá chỉ để điền sẵn số tiền cho người dùng xem trước khi lưu.
  Future<void> _ensureRate() async {
    final (:entry, :wallet, :from) = _reading;
    if (from == null || wallet == null || entry.amount <= 0) return;

    final pair = (from, wallet.currency);
    if (_rates.containsKey(pair) || _rateErrors.containsKey(pair) || !_askedRates.add(pair)) return;
    try {
      final rate = await sl<ExchangeRateService>().getRate(from, wallet.currency);
      if (mounted) setState(() => _rates[pair] = rate);
    } catch (e) {
      if (mounted) setState(() => _rateErrors[pair] = AppException.from(e).message);
    } finally {
      _askedRates.remove(pair);
    }
  }

  void _retryRate() {
    setState(_rateErrors.clear);
    _ensureRate();
  }

  /// Mỗi ví theo bộ danh mục của chủ nó.
  List<Category> get _usableCategories {
    final wallet = _wallet;
    final owned = wallet != null && wallet.isShared
        ? _categories.ofWalletOwner(wallet.customerId)
        : _categories.mine;
    return owned.usableIn(wallet);
  }

  Category? _categoryOf(QuickEntry entry) =>
      _usableCategories.where((c) => c.id == _pickedCategory?.id).firstOrNull ??
      (entry.debtCategory == null
          ? CategoryGuesser.guess(entry.note, categories: _usableCategories, history: _history)
          : _usableCategories
              .where((c) => c.isSystem && c.isActive && c.name == entry.debtCategory)
              .firstOrNull);

  Future<void> _pickCategory(Category? current) async {
    final picked = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: _usableCategories,
          selected: current,
          initialTab: switch (current?.type) { 1 => 1, 3 || 6 => 2, _ => 0 },
          allowCreate: !(_wallet?.isShared ?? false),
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _pickedCategory = picked);
  }

  Future<void> _pickWallet(Wallet? current) async {
    final picked =
        await showWalletPicker(context: context, wallets: _wallets, selected: current);
    if (picked == null || !mounted) return;
    setState(() => _pickedWallet = picked);
    _ensureRate();
  }

  String? _personOf(QuickEntry entry, Category? category) =>
      category != null && TransactionTypeExtension.fromValue(category.type).isDebt
          ? _samePerson[entry.person] ?? entry.person
          : null;

  Future<void> _save() async {
    final entry = _entry;
    final category = _categoryOf(entry);
    final wallet = _wallet;
    final amount = _amount;
    if (_saving || amount == null || amount <= 0 || category == null || wallet == null) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final trip = await sl<TravelModeCubit>().activeEvent();
      await sl<TransactionRepository>().createTransaction(CreateTransactionRequest(
        walletId: wallet.id,
        categoryId: category.id,
        description: category.label,
        amount: amount,
        transactionType: category.type,
        transactionDate: entry.date,
        note: entry.note.isEmpty ? null : entry.note,
        counterparty: _personOf(entry, category),
        eventId: trip != null && trip.accepts(wallet) ? trip.id : null,
      ));
      AppLog.info('Đã lưu giao dịch');
      if (mounted) Navigator.pop(context, const QuickEntrySaved());
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppException.from(e).message;
      });
    }
  }

  void _editMore() {
    final (:entry, :wallet, :from) = _reading;
    final category = _categoryOf(entry);
    final amount = _amount;
    // Chưa có tỉ giá thì để trống số tiền và ghi số gốc vào ghi chú, giống quét hoá đơn.
    final original = amount == null && from != null ? AppMoneyFormat.currency(entry.amount, from) : '';

    Navigator.pop(
      context,
      QuickEntryEditMore(Transaction(
        id: '',
        walletId: wallet?.id ?? '',
        categoryId: category?.id,
        description: '',
        amount: amount ?? 0,
        type: category == null
            ? TransactionType.expense
            : TransactionTypeExtension.fromValue(category.type),
        transactionDate: entry.date,
        note: [entry.note, original].where((part) => part.isNotEmpty).join(' · '),
        counterparty: _personOf(entry, category),
        createdAt: DateTime.now(),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (:entry, :wallet, :from) = _reading;
    final category = _categoryOf(entry);
    final amount = _amount;
    final rateError = from == null ? null : _rateErrors[(from, wallet?.currency ?? '')];
    final hasText = _controller.text.trim().isNotEmpty;
    final canSave = !_saving && amount != null && amount > 0 && category != null && wallet != null;

    return Padding(
      // Bàn phím hệ thống đẩy bảng lên, không thì nó che mất nút Lưu.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        // Nút nằm ngoài phần cuộn: máy thấp mà bàn phím cao thì nút Lưu vẫn hiện trọn.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SheetHeader(l10n.quickEntry, padding: EdgeInsets.zero),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      maxLength: 200,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) {
                        setState(() {});
                        _ensureRate();
                      },
                      onSubmitted: (_) => _save(),
                      decoration: InputDecoration(
                        hintText: l10n.quickEntryHint,
                        counterText: '',
                        prefixIcon: const Icon(Icons.bolt_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!hasText)
                      Text(
                        l10n.quickEntryExamples,
                        style: TextStyle(fontSize: 13, height: 1.5, color: AppTheme.textSecondary),
                      )
                    else ...[
                      Center(
                        child: entry.amount > 0
                            ? MoneyText(
                                amount == null
                                    ? AppMoneyFormat.currency(entry.amount, from ?? '')
                                    : AppMoneyFormat.currency(amount, wallet?.currency ?? ''),
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              )
                            : Text(
                                l10n.quickEntryNoAmount,
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                      ),
                      if (from != null && entry.amount > 0) ...[
                        const SizedBox(height: 4),
                        if (amount != null)
                          Text(
                            l10n.convertedFromNote(AppMoneyFormat.currency(entry.amount, from)),
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                          )
                        else if (rateError != null) ...[
                          Text(
                            rateError,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: AppTheme.errorColor),
                          ),
                          Center(child: TextButton(onPressed: _retryRate, child: Text(l10n.retry))),
                        ] else
                          const Center(
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                      ],
                      const SizedBox(height: 12),
                      FormCard(children: [
                        FormFieldRow(
                          icon: AppIcon.category,
                          label: l10n.category,
                          value: category?.label ?? l10n.chooseCategory,
                          valueColor: category == null ? AppTheme.errorColor : null,
                          onTap: () => _pickCategory(category),
                        ),
                        if (_personOf(entry, category) case final person?) ...[
                          const FormDivider(indent: 68),
                          FormFieldRow(
                            icon: AppIcon.person,
                            label: l10n.debtPerson,
                            value: person,
                          ),
                          SamePersonHint(
                            person: person,
                            names: _people,
                            onPick: (name) => setState(() => _samePerson[entry.person!] = name),
                          ),
                        ],
                        const FormDivider(indent: 68),
                        FormFieldRow(
                          icon: AppIcon.wallet,
                          leading: wallet == null ? null : WalletIconTile(wallet),
                          label: l10n.account,
                          value: wallet?.name ?? l10n.chooseAccount,
                          onTap: () => _pickWallet(wallet),
                        ),
                        const FormDivider(indent: 68),
                        FormFieldRow(
                          icon: AppIcon.calendar,
                          label: l10n.quickEntryDate,
                          value: AppDateFormat.weekdayDate(
                              entry.date, Localizations.localeOf(context).languageCode),
                        ),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(error, style: TextStyle(color: AppTheme.errorColor)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: hasText && !_saving ? _editMore : null,
                      child: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.quickEntryEditMore)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: canSave ? _save : null,
                      child: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.save)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
