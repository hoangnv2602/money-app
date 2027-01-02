import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/locale/device_locale.dart';
import 'package:money_app/core/locale/locale_cubit.dart';
import 'package:money_app/core/locale/system_names.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_period.dart';
import 'package:money_app/features/transaction/domain/services/transaction_csv_exporter.dart';
import 'package:money_app/features/transaction_import/domain/import_field.dart';
import 'package:money_app/features/transaction_import/domain/import_row_parser.dart';
import 'package:money_app/features/transaction_import/domain/import_row.dart';
import 'package:money_app/features/transaction_import/domain/import_table.dart';
import 'package:shared_preferences/shared_preferences.dart';

Category _category(String name, {bool isSystem = true}) =>
    Category(id: name, name: name, icon: '', color: '', isSystem: isSystem);

void main() {
  Future<SharedPreferences> on(Locale device) async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    DeviceLocale.override = device;
    addTearDown(() => DeviceLocale.override = const Locale('vi', 'VN'));
    sl.registerSingleton<LocaleCubit>(LocaleCubit(prefs));
    return prefs;
  }

  setUpAll(() => initializeDateFormatting('en'));
  tearDown(() => sl.reset());

  test('chưa tự chọn thì ngôn ngữ, kiểu ngày và kiểu số theo máy', () async {
    final cases = {
      const Locale('vi', 'VN'): ('vi', AppDatePattern.dmySlash, ',', WeekStartDay.monday),
      const Locale('vi'): ('vi', AppDatePattern.dmySlash, ',', WeekStartDay.monday),
      const Locale('en', 'US'): ('en', AppDatePattern.mdySlash, '.', WeekStartDay.sunday),
      const Locale('en', 'GB'): ('en', AppDatePattern.dmySlash, '.', WeekStartDay.monday),
      const Locale('de', 'DE'): ('de', AppDatePattern.dmySlash, ',', WeekStartDay.monday),
      const Locale('ja', 'JP'): ('ja', AppDatePattern.ymd, '.', WeekStartDay.sunday),
    };
    for (final MapEntry(key: device, value: (language, date, decimal, week)) in cases.entries) {
      final prefs = await on(device);
      expect(sl<LocaleCubit>().state.languageCode, language, reason: '$device');
      expect(DateFormatCubit(prefs).state, date, reason: '$device');
      expect(
          MoneyFormatCubit(prefs).state.separatorStyle,
          decimal == ','
              ? DecimalSeparatorStyle.dotThousandCommaDecimal
              : DecimalSeparatorStyle.commaThousandDotDecimal,
          reason: '$device');
      expect(WeekStartCubit(prefs).state, week, reason: '$device');
    }
  });

  test('danh mục có sẵn hiện tên tiếng Anh, danh mục tự đặt giữ nguyên', () async {
    await on(const Locale('en', 'US'));
    expect(_category('Ăn uống').label, 'Food & drinks');
    expect(_category('Ăn uống', isSystem: false).label, 'Ăn uống');
    expect(_category('Trà sữa').label, 'Trà sữa');
    expect(currencyName('VND', 'Việt Nam Đồng'), 'Vietnamese dong');
    expect(AppException.from(Exception()).message, 'Something went wrong. Please try again.');

    await sl<LocaleCubit>().setLocale(const Locale('vi'));
    expect(_category('Ăn uống').label, 'Ăn uống');
  });

  test('file xuất bằng tiếng Anh nhập lại được', () async {
    await on(const Locale('en', 'US'));
    final now = DateTime(2026, 8, 20, 9);
    Transaction tx(TransactionType type) => Transaction(
        id: type.name, walletId: 'w', description: '', amount: 12.5, type: type,
        transactionDate: now, createdAt: now, note: 'x', counterparty: 'Ann');
    for (final type in TransactionType.values) {
      final table = ImportTable.detect(TransactionCsvExporter.rows(
          [tx(type)], {'w': 'USD'}, walletNameById: {'w': 'Cash'}));
      expect(table.columns.keys, containsAll(ImportField.values.toSet()
          .difference({ImportField.moneyIn, ImportField.moneyOut})), reason: type.name);
      final (rows, issues) = ImportRowParser.parse(table, now: now);
      expect(issues, isEmpty);
      expect(rows.single.isOutgoing, type.isOutgoing, reason: type.name);
      expect(rows.single.kind, switch (type) {
        _ when type.isTransfer => ImportKind.transfer,
        _ when type.isAdjustment => ImportKind.adjustment,
        _ when type.isDebt => ImportKind.debt,
        _ => ImportKind.normal,
      }, reason: type.name);
    }
  });

  test('nhãn kỳ bằng tiếng Anh', () async {
    await on(const Locale('en', 'US'));
    final now = DateTime(2026, 8, 20);
    expect(TransactionPeriod.label(PeriodMode.month, TransactionPeriod.current, now: now), 'This month');
    expect(TransactionPeriod.modeLabel(PeriodMode.week), 'By week');
  });

  /// Chữ viết cứng trong code thì người dùng tiếng Anh vẫn thấy tiếng Việt.
  test('không viết cứng chữ tiếng Việt ngoài bộ dịch', () {
    const keepsVietnamese = {
      // Từ khoá để đọc câu tiếng Việt và tên danh mục do server cấp.
      'category_guesser.dart', 'category_icon_set.dart', 'import_category_parent.dart', 'quick_entry_parser.dart', 'vietnamese_text.dart', 'system_names.dart', 'translated_names.dart', 'quick_entry_languages.dart',
      'import_row_parser.dart', 'import_plan.dart', 'bank_notification_parser.dart', 'debt_person_page.dart',
      'transfer_page.dart',
      // Đã chọn theo ngôn ngữ ngay tại chỗ.
      'app_money_format.dart', 'app_date_picker.dart', 'transaction_calendar_page.dart',
      'amount_field.dart',
      // Chỉ có trong bản thử.
      'trial_store.dart',
      // Lỗi lập trình, người dùng không gặp.
      'app_log.dart', 'sync_api.dart', 'sync_engine.dart', 'auth_remote_datasource.dart',
      'app_constants.dart', 'app_config.dart', 'app.dart',
    };
    final literal = RegExp("'[^'\n]*[àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵ][^'\n]*'",
        caseSensitive: false);
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final name = file.uri.pathSegments.last;
      if (!name.endsWith('.dart') || keepsVietnamese.contains(name) || file.path.contains('l10n')) continue;
      var inLog = false;
      for (final (i, line) in file.readAsLinesSync().indexed) {
        if (line.contains('AppLog.')) inLog = true;
        final isComment = line.trimLeft().startsWith('//');
        // Nhật ký chỉ lập trình viên đọc.
        if (!inLog && !isComment && literal.hasMatch(line)) found.add('$name:${i + 1} ${line.trim()}');
        if (line.trimRight().endsWith(';')) inLog = false;
      }
    }
    expect(found, isEmpty);
  });
}
