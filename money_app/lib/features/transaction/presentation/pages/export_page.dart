import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/utils/file_export.dart';
import '../../../../core/utils/xlsx_writer.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/form_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/services/export_filter.dart';
import '../../domain/services/transaction_csv_exporter.dart';

enum _Range { all, thisMonth, lastMonth, thisYear, custom }

enum _Format { excel, csv }

/// Chọn ví, thời gian, loại và định dạng rồi xuất giao dịch ra file.
class ExportPage extends StatefulWidget {
  const ExportPage({super.key});

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  List<Transaction>? _transactions;
  List<Wallet> _wallets = const [];
  Map<String, String> _categoryNames = const {};
  bool _offline = false;
  String? _loadError;
  String? _exportError;
  bool _exporting = false;

  Wallet? _wallet;
  _Range _range = _Range.all;
  late DateTime _from = MonthStart.of(DateTime.now());
  DateTime _to = DateTime.now();
  ExportType _type = ExportType.all;
  _Format _format = _Format.excel;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final wallets = await sl<WalletRepository>().getWallets();
      final categories = await sl<CategoryRepository>().getCategories();
      final (transactions, offline) = await _readAll();
      if (!mounted) return;
      setState(() {
        _wallets = wallets;
        _categoryNames = {for (final c in categories) c.id: c.label};
        _transactions = transactions;
        _offline = offline;
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = AppException.from(e).message);
    }
  }

  /// Lấy cả sổ một lần rồi lọc tại chỗ, để đổi lựa chọn là thấy ngay số giao dịch.
  Future<(List<Transaction>, bool)> _readAll() async {
    final repository = sl<TransactionRepository>();
    try {
      return (await repository.getTransactions(pageSize: 100000, forceRefresh: true), false);
    } on AppException catch (e) {
      if (!e.isOffline) rethrow;
      return (await repository.getTransactions(), true);
    }
  }

  (DateTime?, DateTime?) get _dates {
    final month = MonthStart.of(DateTime.now());
    final year = DateTime.now().year;
    return switch (_range) {
      _Range.all => (null, null),
      _Range.thisMonth => (month, DateTime(month.year, month.month + 1, month.day - 1)),
      _Range.lastMonth => (
          DateTime(month.year, month.month - 1, month.day),
          DateTime(month.year, month.month, month.day - 1),
        ),
      _Range.thisYear => (DateTime(year), DateTime(year, 12, 31)),
      _Range.custom => (_from, _to),
    };
  }

  List<Transaction> get _selected {
    final (from, to) = _dates;
    return ExportFilter(walletId: _wallet?.id, from: from, to: to, type: _type)
        .apply(_transactions ?? const []);
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _exporting = true;
      _exportError = null;
    });

    try {
      final selected = _selected;
      final rows = TransactionCsvExporter.rows(
        selected,
        {for (final w in _wallets) w.id: w.currency},
        walletNameById: {for (final w in _wallets) w.id: w.name},
        categoryNameById: _categoryNames,
      );
      final stamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
      final (String extension, String mimeType, Uint8List bytes) = switch (_format) {
        _Format.excel => (
            'xlsx',
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            XlsxWriter.write(rows, sheetName: l10n.exportTitle),
          ),
        _Format.csv => ('csv', 'text/csv', utf8.encode(TransactionCsvExporter.encode(rows))),
      };

      await shareFile(fileName: 'giao-dich-$stamp.$extension', bytes: bytes, mimeType: mimeType);
      AppLog.info('Đã xuất ${selected.length} giao dịch.');
    } catch (e) {
      AppLog.error('Không xuất được file', e);
      if (mounted) {
        setState(() => _exportError = l10n.exportFailed(AppException.from(e).message));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _choose<T>(List<(T, String)> options, T current, void Function(T) apply) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final (value, label) in options)
                ListTile(
                  title: Text(label),
                  trailing:
                      value == current ? Icon(Icons.check, color: AppTheme.primaryColor) : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => apply(value));
                  },
                ),
            ],
          ),
        ),
      );

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: isFrom ? _from : _to,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        if (_to.isBefore(picked)) _to = picked;
      } else {
        _to = picked;
        if (picked.isBefore(_from)) _from = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          l10n.exportTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: switch ((_loadError, _transactions)) {
        (final error?, _) => _buildError(l10n, error),
        (_, null) => const Center(child: CircularProgressIndicator()),
        _ => _buildForm(l10n),
      },
    );
  }

  Widget _buildError(AppLocalizations l10n, String error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 48, color: AppTheme.textSecondary),
              const SizedBox(height: 12),
              Text(error,
                  textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _load, child: Text(l10n.retry)),
            ],
          ),
        ),
      );

  Widget _buildForm(AppLocalizations l10n) {
    final ranges = [
      (_Range.all, l10n.exportAllTime),
      (_Range.thisMonth, l10n.thisMonthLabel),
      (_Range.lastMonth, l10n.exportLastMonth),
      (_Range.thisYear, l10n.exportThisYear),
      (_Range.custom, l10n.exportCustomRange),
    ];
    final types = [
      (ExportType.all, l10n.exportAllTypes),
      (ExportType.expense, l10n.tabExpense),
      (ExportType.income, l10n.tabIncome),
      (ExportType.debt, l10n.tabDebt),
    ];
    final formats = [
      (_Format.excel, l10n.exportExcel),
      (_Format.csv, l10n.exportCsvFormat),
    ];
    String labelOf<T>(List<(T, String)> options, T value) =>
        options.firstWhere((o) => o.$1 == value).$2;

    final count = _selected.length;
    final hint = TextStyle(fontSize: 13, color: AppTheme.textSecondary);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FormCard(children: [
          FormFieldRow(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.walletLabel,
            value: _wallet?.name ?? l10n.allWallets,
            onTap: () => _choose<Wallet?>(
              [(null, l10n.allWallets), for (final w in _wallets) (w, w.name)],
              _wallet,
              (w) => _wallet = w,
            ),
          ),
          const FormDivider(),
          FormFieldRow(
            icon: Icons.date_range_outlined,
            label: l10n.exportRange,
            value: labelOf(ranges, _range),
            onTap: () => _choose(ranges, _range, (r) => _range = r),
          ),
          if (_range == _Range.custom) ...[
            const FormDivider(),
            FormFieldRow(
              icon: Icons.first_page,
              label: l10n.fromDate,
              value: AppDateFormat.date(_from),
              onTap: () => _pickDate(isFrom: true),
            ),
            const FormDivider(),
            FormFieldRow(
              icon: Icons.last_page,
              label: l10n.toDate,
              value: AppDateFormat.date(_to),
              onTap: () => _pickDate(isFrom: false),
            ),
          ],
          const FormDivider(),
          FormFieldRow(
            icon: Icons.swap_vert,
            label: l10n.exportType,
            value: labelOf(types, _type),
            onTap: () => _choose(types, _type, (t) => _type = t),
          ),
          const FormDivider(),
          FormFieldRow(
            icon: Icons.description_outlined,
            label: l10n.exportFormat,
            value: labelOf(formats, _format),
            onTap: () => _choose(formats, _format, (f) => _format = f),
          ),
        ]),
        const SizedBox(height: 16),
        Text(count == 0 ? l10n.exportNothing : l10n.exportCount(count), style: hint),
        if (_type != ExportType.all) Text(l10n.exportTypeNote, style: hint),
        if (_offline) Text(l10n.exportOfflineNote, style: hint),
        if (_exportError case final error?)
          Text(error, style: const TextStyle(fontSize: 13, color: AppTheme.errorColor)),
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: count == 0 || _exporting ? null : _export,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              l10n.exportAction,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
