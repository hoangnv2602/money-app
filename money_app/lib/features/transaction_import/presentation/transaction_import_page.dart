import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../../core/plan/plan_limits.dart';
import '../../../core/di/injection.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/finance/debt_balance.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_date_format.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/app_money_format.dart';
import '../../../core/utils/category_icons.dart';
import '../../../core/utils/category_look.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/category_glyph.dart';
import '../../../core/widgets/form_card.dart';
import '../../../core/widgets/form_save_bar.dart';
import '../../../core/widgets/wallet_picker.dart';
import '../../../l10n/app_localizations.dart';
import '../../category/domain/entities/category.dart';
import '../../category/domain/repositories/category_repository.dart';
import '../../category/domain/requests/create_category_request.dart';
import '../../category/presentation/pages/category_picker_page.dart';
import '../../transaction/domain/entities/transaction.dart';
import '../../transaction/domain/repositories/transaction_repository.dart';
import '../../transaction/domain/requests/create_transaction_request.dart';
import '../../wallet/domain/entities/wallet.dart';
import '../../wallet/domain/repositories/wallet_repository.dart';
import '../domain/import_category_group.dart';
import '../domain/import_field.dart';
import '../domain/import_issue.dart';
import '../domain/import_person_match.dart';
import '../domain/import_category_parent.dart';
import '../domain/import_plan.dart';
import '../domain/import_row.dart';
import '../domain/import_row_parser.dart';
import '../domain/import_table.dart';
import '../domain/planned_transaction.dart';
import '../domain/table_reader.dart';
import '../domain/transaction_import_repository.dart';
import '../../../core/locale/app_text.dart';
import '../../../core/utils/category_icon_set.dart';
import '../../../core/widgets/app_icon_tile.dart';

/// Tên và nội dung file người dùng đã chọn.
typedef PickedFile = ({String name, Uint8List bytes});

Future<PickedFile?> _pickFile() async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'CSV, Excel',
        extensions: ['csv', 'xlsx', 'txt', 'tsv'],
        // Android gắn cho file .csv nhiều kiểu khác nhau tuỳ app đã lưu nó.
        mimeTypes: [
          'text/csv',
          'text/comma-separated-values',
          'text/tab-separated-values',
          'text/plain',
          'application/csv',
          'application/vnd.ms-excel',
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ],
        uniformTypeIdentifiers: [
          'public.comma-separated-values-text',
          'public.tab-separated-values-text',
          'public.plain-text',
          'org.openxmlformats.spreadsheetml.sheet',
        ],
      ),
    ],
  );
  return file == null ? null : (name: file.name, bytes: await file.readAsBytes());
}

/// Nhập giao dịch từ CSV/Excel: chọn file, xem trước, nhập, hoàn tác nếu sai.
class TransactionImportPage extends StatefulWidget {
  final Future<PickedFile?> Function() pickFile;

  const TransactionImportPage({super.key, this.pickFile = _pickFile});

  @override
  State<TransactionImportPage> createState() => _TransactionImportPageState();
}

class _TransactionImportPageState extends State<TransactionImportPage> {
  static const _shortList = 5;
  static const _maxNote = 500;
  static const _maxPerson = 100;

  bool _busy = false;
  String? _error;

  String _fileName = '';
  ImportTable? _table;
  ImportPlan? _plan;

  List<Wallet> _wallets = const [];
  List<Category> _categories = const [];
  List<Transaction> _history = const [];
  final _walletChoices = <String, Wallet>{};
  final _categoryChoices = <String, Category>{};

  List<ImportPersonMatch> _people = const [];

  /// Khoá của những tên người dùng xác nhận là cùng một người.
  final _samePeople = <String>{};

  /// Null = chưa đụng tới, theo gợi ý của app.
  bool? _keepBalanceChoice;
  bool _showAllCategories = false;

  List<String>? _importedIds;
  int _importedCount = 0;
  bool _undone = false;

  Future<void> _choose() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _error = null);
    try {
      final file = await widget.pickFile();
      if (file == null || !mounted) return;
      setState(() => _busy = true);

      final wallets = await sl<WalletRepository>().getWallets();
      final categories = await sl<CategoryRepository>().getCategories();
      final history = await sl<TransactionRepository>().getTransactions(pageSize: 1000000);
      final table = ImportTable.detect(TableReader.read(file.bytes));
      if (!mounted) return;

      setState(() {
        _wallets = wallets.where((w) => !w.isShared).toList();
        _categories = categories.mine;
        _history = history;
        _fileName = file.name;
        _table = table;
        _walletChoices.clear();
        _categoryChoices.clear();
        _samePeople.clear();
        _keepBalanceChoice = null;
        _showAllCategories = false;
        if (_wallets.isEmpty) {
          _table = null;
          _error = l10n.importNeedWallet;
        }
        _replan();
      });
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      AppLog.error('Không mở được file để nhập', e);
      if (mounted) setState(() => _error = AppException.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _replan() {
    final table = _table;
    if (table == null || !table.isReady) {
      _plan = null;
      _people = const [];
      return;
    }
    final (rows, issues) = ImportRowParser.parse(table, now: DateTime.now());
    _plan = ImportPlan.build(
      rows: rows,
      issues: issues,
      wallets: _wallets,
      categories: _categories,
      history: _history,
      defaultWallet: _wallets.where((w) => w.isDefault).firstOrNull ?? _wallets.first,
      walletChoices: _walletChoices,
      categoryChoices: _categoryChoices,
    );
    _people = ImportPersonMatch.find(
      planned: _plan!.transactions,
      history: _history,
      ownWalletIds: {for (final w in _wallets) w.id},
      language: appText.localeName,
    );
  }

  /// Ví đang có tiền thì số dư đó thường là số thật hôm nay; cộng thêm cả lịch sử cũ vào là sai.
  bool get _keepBalance =>
      _keepBalanceChoice ??
      _wallets.any((w) => _plan!.balanceChanges.containsKey(w.id) && w.balance != 0);

  Future<void> _import() async {
    final plan = _plan!;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final created = await _createCategories(plan, l10n);
      final requests = [
        if (_keepBalance) ..._balanceFixes(plan, l10n),
        for (final t in plan.transactions)
          _requestOf(t, t.category ?? created[t.newCategoryKey], l10n),
      ];
      final ids = await sl<TransactionImportRepository>().importAll(requests);
      AppLog.info('Đã nhập ${plan.transactions.length} giao dịch từ file');
      if (!mounted) return;
      setState(() {
        _importedIds = ids;
        _importedCount = plan.transactions.length;
      });
    } catch (e) {
      AppLog.error('Không nhập được file', e);
      if (mounted) setState(() => _error = AppException.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Map<String, Category>> _createCategories(ImportPlan plan, AppLocalizations l10n) async {
    final missing = plan.categoryGroups.where((g) => g.category == null).toList();
    if (missing.isEmpty) return const {};

    // Báo trước khi tạo cái nào, để không dừng giữa chừng. Người dùng chọn danh mục có sẵn ở bước
    // xem trước là nhập được.
    final blocked = missing.where((g) => g.isOutgoing).toList();
    if (blocked.isNotEmpty && !(await sl<PlanLimitsStore>().refresh()).canCreateExpenseCategory) {
      throw AppException(l10n.importNeedsPremiumCategory(blocked.map((g) => g.newName).join(', ')));
    }

    final groups = await sl<CategoryRepository>().getCategoryGroups();
    final created = <String, Category>{};
    for (final group in missing) {
      final type = group.isOutgoing ? 2 : 1;
      final parent = groups.where((g) => g.types.contains(type)).firstOrNull;
      if (parent == null) throw AppException(l10n.importNoGroup);

      // Con phải cùng nhóm với cha, không thì server từ chối.
      final family = ImportCategoryParent.of(group.newName, type: type, categories: _categories);
      final familyGroup = family == null ? null : groups.where((g) => g.name == family.groupName).firstOrNull;

      final category = await sl<CategoryRepository>().createCategory(
        CreateCategoryRequest(
          name: group.newName,
          icon: CategoryLook.of(group.newName, null, null).$1,
          color: CategoryLook.of(group.newName, null, null).$2,
          categoryGroupId: familyGroup?.id ?? parent.id,
          parentCategoryId: familyGroup == null ? null : family!.id,
          transactionType: type,
        ),
      );
      created[group.key] = category;
      // Hỏng ở danh mục sau rồi bấm lại thì không tạo cái này lần nữa.
      _categoryChoices[group.key] = category;
    }
    return created;
  }

  CreateTransactionRequest _requestOf(
    PlannedTransaction t,
    Category? category,
    AppLocalizations l10n,
  ) {
    final row = t.row;
    final person = _personOf(row.person);
    return CreateTransactionRequest(
      walletId: t.walletId,
      categoryId: category?.id,
      description:
          category?.label ??
          (row.kind == ImportKind.transfer ? l10n.transfer : l10n.balanceAdjustmentTitle),
      amount: row.amount,
      transactionType: t.type.value,
      transactionDate: row.date,
      note: row.note.isEmpty ? null : _clip(row.note, _maxNote),
      counterparty: t.type.isDebt && person.isNotEmpty ? _clip(person, _maxPerson) : null,
      dueDate: t.type.isDebt ? row.dueDate : null,
    );
  }

  String _personOf(String name) {
    final key = DebtBalance.keyOf(name);
    if (!_samePeople.contains(key)) return name;
    return _people.where((match) => match.key == key).firstOrNull?.target ?? name;
  }

  static String _clip(String text, int max) => text.length > max ? text.substring(0, max) : text;

  /// Đặt trước giao dịch đầu tiên của ví để số dư từng ngày sau đó khớp với lịch sử vừa nhập.
  List<CreateTransactionRequest> _balanceFixes(ImportPlan plan, AppLocalizations l10n) => [
    for (final MapEntry(key: walletId, value: change) in plan.balanceChanges.entries)
      if (change != 0)
        CreateTransactionRequest(
          walletId: walletId,
          description: l10n.balanceAdjustmentTitle,
          amount: Money.fromStorage(change.abs()),
          transactionType:
              (change > 0 ? TransactionType.adjustmentDecrease : TransactionType.adjustmentIncrease)
                  .value,
          transactionDate: plan.transactions
              .where((t) => t.walletId == walletId)
              .map((t) => t.row.date)
              .reduce((a, b) => a.isBefore(b) ? a : b)
              .subtract(const Duration(minutes: 1)),
          note: appText.importBalanceNote,
        ),
  ];

  Future<void> _undo() async {
    setState(() => _busy = true);
    try {
      await sl<TransactionImportRepository>().undo(_importedIds!);
      if (mounted) setState(() => _undone = true);
    } catch (e) {
      if (mounted) setState(() => _error = AppException.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickColumn(ImportField field) async {
    final l10n = AppLocalizations.of(context)!;
    final table = _table!;
    final current = table.columns[field] ?? -1;
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (var i = -1; i < table.headers.length; i++)
              ListTile(
                title: Text(i < 0 ? l10n.importColumnNone : table.headers[i]),
                subtitle: i < 0 ? null : Text(_sampleOf(table, i), maxLines: 1),
                trailing: i == current ? Icon(Icons.check, color: AppTheme.primaryColor) : null,
                onTap: () => Navigator.pop(context, i),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _table = table.withColumn(field, picked < 0 ? null : picked);
      _walletChoices.clear();
      _categoryChoices.clear();
      _samePeople.clear();
      _replan();
    });
  }

  String _sampleOf(ImportTable table, int column) => table.rows
      .map((r) => column < r.length ? r[column] : null)
      .where((c) => c != null && '$c'.trim().isNotEmpty)
      .take(3)
      .map((c) => c is DateTime ? AppDateFormat.date(c) : '$c')
      .join(', ');

  Future<void> _pickWallet(String name, Wallet current) async {
    final picked = await showWalletPicker(
      context: context,
      wallets: _wallets.where((w) => w.isActive || w.id == current.id).toList(),
      selected: current,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _walletChoices[name] = picked;
      _replan();
    });
  }

  Future<void> _pickCategory(ImportCategoryGroup group) async {
    // Chỉ đưa danh mục cùng chiều tiền: chọn nhầm chiều là khoản chi thành khoản thu.
    final options = _categories
        .where((c) => TransactionTypeExtension.fromValue(c.type).isOutgoing == group.isOutgoing)
        .toList();
    final picked = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: options,
          selected: group.category,
          initialTab: group.isOutgoing ? 0 : 1,
          allowCreate: false,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _categoryChoices[group.key] = picked;
      _replan();
    });
  }

  void _showIssues(List<ImportIssue> issues) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      builder: (_) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          itemCount: issues.length,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              l10n.importIssueLine(issues[i].line, issues[i].reason),
              style: TextStyle(color: AppTheme.textPrimary),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = _plan;
    final isDone = _importedIds != null;

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(title: Text(l10n.importFile)),
        body: isDone
            ? _buildDone(l10n)
            : _table == null
            ? _buildIntro(l10n)
            : _buildPreview(l10n, _table!, plan),
        bottomNavigationBar: isDone
            ? FormSaveBar(
                label: l10n.importFinish,
                saving: _busy,
                onPressed: () => Navigator.pop(context),
              )
            : _table == null
            ? FormSaveBar(label: l10n.importChooseFile, saving: _busy, onPressed: _choose)
            : FormSaveBar(
                label: l10n.importButton(plan?.transactions.length ?? 0),
                saving: _busy,
                onPressed: plan == null || plan.transactions.isEmpty ? null : _import,
              ),
      ),
    );
  }

  Widget _buildIntro(AppLocalizations l10n) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const SizedBox(height: 24),
      const AppIconTile(AppIcon.importFile, size: 72),
      const SizedBox(height: 16),
      Text(
        l10n.importIntro,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
      ),
      const SizedBox(height: 12),
      Text(
        l10n.importHelp,
        textAlign: TextAlign.center,
        style: TextStyle(height: 1.5, color: AppTheme.textSecondary),
      ),
      if (_error case final error?) FormErrorBox(error),
    ],
  );

  Widget _buildDone(AppLocalizations l10n) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const SizedBox(height: 24),
      Icon(
        _undone ? Icons.undo : Icons.check_circle_outline,
        size: 64,
        color: _undone ? AppTheme.textSecondary : AppTheme.successColor,
      ),
      const SizedBox(height: 16),
      Text(
        _undone ? l10n.importUndone : l10n.importDone(_importedCount),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
      ),
      const SizedBox(height: 16),
      if (!_undone)
        Center(
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _undo,
            icon: const Icon(Icons.undo),
            label: Text(l10n.importUndo),
          ),
        ),
      if (_error case final error?) FormErrorBox(error),
    ],
  );

  Widget _buildPreview(AppLocalizations l10n, ImportTable table, ImportPlan? plan) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      FormCard(
        children: [
          FormFieldRow(
            icon: AppIcon.document,
            label: plan == null
                ? l10n.importColumnsMissing
                : plan.transactions.isEmpty
                ? l10n.importNothing
                : _rangeOf(l10n, plan),
            value: _fileName,
            trailing: IconButton(
              icon: Icon(Icons.folder_open_outlined, color: AppTheme.textSecondary),
              tooltip: l10n.importOtherFile,
              onPressed: _busy ? null : _choose,
            ),
          ),
        ],
      ),
      if (_error case final error?) FormErrorBox(error),
      if (plan != null) ..._buildPlan(l10n, plan),
      _buildTitle(l10n.importColumns),
      FormCard(
        children: [
          for (final (index, field) in ImportField.values.indexed) ...[
            if (index > 0) const FormDivider(indent: 16),
            FormFieldRow(
              label: _fieldLabel(l10n, field),
              value: switch (table.columns[field]) {
                null => l10n.importColumnNone,
                final column => table.headers[column],
              },
              valueColor: table.columns.containsKey(field) ? null : AppTheme.textSecondary,
              onTap: _busy ? null : () => _pickColumn(field),
            ),
          ],
        ],
      ),
    ],
  );

  List<Widget> _buildPlan(AppLocalizations l10n, ImportPlan plan) {
    final groups = _showAllCategories
        ? plan.categoryGroups
        : plan.categoryGroups.take(_shortList).toList();
    final hasTransfers = plan.transactions.any((t) => t.row.kind == ImportKind.transfer);

    return [
      if (plan.duplicates > 0) _buildNote(l10n.importDuplicates(plan.duplicates)),
      if (hasTransfers) _buildNote(l10n.importTransfersNote),
      if (plan.issues.isNotEmpty) ...[
        const SizedBox(height: 12),
        FormCard(
          children: [
            FormFieldRow(
              icon: AppIcon.warning,
              label: l10n.importIssueLine(plan.issues.first.line, plan.issues.first.reason),
              value: l10n.importIssues(plan.issues.length),
              onTap: () => _showIssues(plan.issues),
            ),
          ],
        ),
      ],
      if (plan.wallets.isNotEmpty) ...[
        _buildTitle(l10n.importWallets),
        FormCard(
          children: [
            for (final (index, MapEntry(key: name, value: wallet))
                in plan.wallets.entries.indexed) ...[
              if (index > 0) const FormDivider(),
              FormFieldRow(
                leading: WalletIconTile(wallet),
                label: name.isEmpty ? l10n.importWalletUnnamed : name,
                value: '${wallet.name} (${wallet.currency})',
                onTap: _busy ? null : () => _pickWallet(name, wallet),
              ),
            ],
          ],
        ),
      ],
      if (groups.isNotEmpty) ...[
        _buildTitle(l10n.importCategories),
        FormCard(
          children: [
            for (final (index, group) in groups.indexed) ...[
              if (index > 0) const FormDivider(),
              FormFieldRow(
                leading: _iconOf(group.category, group.newName),
                label: l10n.importCategoryDetail(
                  group.name.isEmpty ? l10n.importCategoryUnnamed : group.name,
                  group.count,
                ),
                value: group.category?.label ?? l10n.importCategoryNew(group.newName),
                onTap: _busy ? null : () => _pickCategory(group),
              ),
            ],
            if (groups.length < plan.categoryGroups.length)
              TextButton(
                onPressed: () => setState(() => _showAllCategories = true),
                child: Text('${l10n.viewAll} (${plan.categoryGroups.length})'),
              ),
          ],
        ),
      ],
      if (_people.isNotEmpty) ...[
        _buildTitle(l10n.importSimilarNames),
        FormCard(
          children: [
            for (final (index, match) in _people.indexed) ...[
              if (index > 0) const FormDivider(indent: 16),
              Material(
                type: MaterialType.transparency,
                child: SwitchListTile(
                  value: _samePeople.contains(match.key),
                  onChanged: _busy
                      ? null
                      : (same) => setState(() => same
                          ? _samePeople.add(match.key)
                          : _samePeople.remove(match.key)),
                  title: Text(
                    l10n.importRecordAs(match.name, match.target),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        _buildNote(l10n.importSimilarNamesHelp),
      ],
      if (plan.transactions.isNotEmpty) ...[
        const SizedBox(height: 20),
        _buildBalance(l10n, plan),
        _buildTitle(l10n.importSample),
        FormCard(
          children: [
            for (final (index, t) in plan.transactions.take(_shortList).indexed) ...[
              if (index > 0) const FormDivider(),
              _buildSample(t),
            ],
          ],
        ),
      ],
    ];
  }

  Widget _buildBalance(AppLocalizations l10n, ImportPlan plan) {
    final changes = plan.balanceChanges;
    return FormCard(
      children: [
        Material(
          type: MaterialType.transparency,
          child: SwitchListTile(
            value: _keepBalance,
            onChanged: _busy ? null : (value) => setState(() => _keepBalanceChoice = value),
            title: Text(
              l10n.importKeepBalance,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            subtitle: Text(
              l10n.importKeepBalanceHelp,
              style: TextStyle(fontSize: 12, height: 1.4, color: AppTheme.textSecondary),
            ),
          ),
        ),
        for (final wallet in _wallets.where((w) => changes.containsKey(w.id))) ...[
          const FormDivider(indent: 16),
          FormFieldRow(
            label: '${l10n.importBalanceAfter} · ${wallet.name}',
            value: AppMoneyFormat.currency(
              Money.fromStorage(
                Money.toStorage(wallet.balance) + (_keepBalance ? 0 : changes[wallet.id]!),
              ),
              wallet.currency,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSample(PlannedTransaction t) {
    final wallet = _wallets.firstWhere((w) => w.id == t.walletId);
    final group = _plan!.categoryGroups.where((g) => g.key == t.newCategoryKey).firstOrNull;
    final name = t.category?.label ?? group?.newName;
    final title = name ?? t.type.displayName;
    final amount = AppMoneyFormat.currency(t.row.amount, wallet.currency);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          name == null
              ? AppIconTile(t.row.kind == ImportKind.transfer ? AppIcon.transfer : AppIcon.adjust)
              : _iconOf(t.category, name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                Text(
                  [
                    AppDateFormat.date(t.row.date),
                    if (t.row.note.isNotEmpty) t.row.note,
                  ].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${t.type.isOutgoing ? '-' : '+'}$amount',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: t.type.isOutgoing ? AppTheme.textPrimary : AppTheme.successColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Danh mục sắp tạo thì hiện đúng hình nó sẽ có sau khi nhập.
  Widget _iconOf(Category? category, String newName) {
    final (icon, color) = CategoryLook.of(category?.name ?? newName, category?.icon, category?.color);
    return CategoryIconTile(icon, color: parseCategoryColor(color));
  }

  Widget _buildTitle(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(
      text,
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
    ),
  );

  Widget _buildNote(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
    child: Text(text, style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
  );

  String _rangeOf(AppLocalizations l10n, ImportPlan plan) {
    final dates = plan.transactions.map((t) => t.row.date).toList()..sort();
    return l10n.importRange(
      dates.length,
      AppDateFormat.date(dates.first),
      AppDateFormat.date(dates.last),
    );
  }

  String _fieldLabel(AppLocalizations l10n, ImportField field) => switch (field) {
    ImportField.date => l10n.importFieldDate,
    ImportField.amount => l10n.importFieldAmount,
    ImportField.moneyIn => l10n.importFieldMoneyIn,
    ImportField.moneyOut => l10n.importFieldMoneyOut,
    ImportField.type => l10n.importFieldType,
    ImportField.category => l10n.importFieldCategory,
    ImportField.wallet => l10n.importFieldWallet,
    ImportField.currency => l10n.importFieldCurrency,
    ImportField.note => l10n.importFieldNote,
    ImportField.person => l10n.importFieldPerson,
    ImportField.dueDate => l10n.importFieldDueDate,
  };
}
