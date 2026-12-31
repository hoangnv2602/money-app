import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../../l10n/app_localizations.dart';
import '../finance/finance_service.dart';
import '../settings/month_start_cubit.dart';
import '../utils/app_log.dart';
import '../utils/app_money_format.dart';
import '../utils/money.dart';

/// Nơi giữ dữ liệu cho widget, tách ra để test không cần tới hệ điều hành.
abstract class WidgetStore {
  Future<void> write(Map<String, String?> values);
}

class NativeWidgetStore implements WidgetStore {
  /// Trùng với hai file .entitlements và `MonthWidget.swift` trong `ios/`.
  static const appGroup = 'group.com.supperapp.moneyApp';

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> write(Map<String, String?> values) async {
    if (!isSupported) return;
    await HomeWidget.setAppGroupId(appGroup);
    for (final MapEntry(:key, :value) in values.entries) {
      await HomeWidget.saveWidgetData<String>(key, value);
    }
    await HomeWidget.updateWidget(
      qualifiedAndroidName: 'com.supperapp.money_app.MonthWidgetProvider',
      iOSName: 'MonthWidget',
    );
  }
}

/// Widget "thu chi tháng này" ở màn hình chính của điện thoại.
///
/// Widget chỉ hiện chữ app đã ghi sẵn, không tự tính: tính lại ở Kotlin và Swift là có thêm hai
/// chỗ để lệch số. Nhãn luôn kèm tháng, nên lâu không mở app thì số cũ vẫn đúng với nhãn của nó.
class HomeScreenWidget {
  static const _hidden = '••••••';

  final FinanceService _finance;
  final WidgetStore _store;
  final bool Function() _isLocked;
  final AppLocalizations Function() _l10n;
  final DateTime Function() _clock;

  /// Tăng mỗi lần xoá: lượt tính dở của tài khoản cũ không được ghi đè lên sau khi đã xoá.
  int _session = 0;

  HomeScreenWidget(
    this._finance,
    this._store, {
    required bool Function() isLocked,
    required AppLocalizations Function() l10n,
    DateTime Function()? clock,
  })  : _isLocked = isLocked,
        _l10n = l10n,
        _clock = clock ?? DateTime.now;

  /// Khớp số với Tổng quan: từ đầu tháng tới lúc này, theo loại tiền của ví mặc định.
  Future<void> refresh() async {
    final session = _session;
    try {
      if ((await _finance.ownWalletCurrencies()).isEmpty) return;

      final now = _clock();
      final start = MonthStart.of(now);
      final currency = await _finance.resolveCurrency(null);
      final totals = await _finance.totals(currency: currency, start: start, end: now);
      if (session != _session) return;

      final l10n = _l10n();
      // Khoá app để người cầm máy không xem được số tiền, thì widget cũng không được hiện.
      String money(int amount) =>
          _isLocked() ? _hidden : AppMoneyFormat.currency(Money.fromStorage(amount), currency);

      await _store.write({
        'month': l10n.monthYear(start.month, start.year),
        'expense_label': l10n.tabExpense,
        'expense': money(totals.expense),
        'income_label': l10n.tabIncome,
        'income': money(totals.income),
        'add_label': l10n.widgetAdd,
      });
    } catch (e, stackTrace) {
      AppLog.error('Không cập nhật được widget màn hình chính', e, stackTrace);
    }
  }

  /// Đăng xuất: số tiền của tài khoản cũ không được nằm lại ngoài màn hình chính.
  Future<void> clear() async {
    _session++;
    try {
      await _store.write(const {
        'month': null,
        'expense_label': null,
        'expense': null,
        'income_label': null,
        'income': null,
        'add_label': null,
      });
    } catch (e, stackTrace) {
      AppLog.error('Không xoá được widget màn hình chính', e, stackTrace);
    }
  }

  /// Màn cần mở khi bấm vào widget; null = chỉ mở app.
  static String? routeOf(Uri? uri) => uri?.host == 'add' ? '/transactions/add' : null;

  /// Bấm widget để mở app, cả lúc app đã tắt hẳn lẫn đang chạy nền.
  static Future<void> listenForTaps(void Function(String route) open) async {
    if (!NativeWidgetStore.isSupported) return;
    void handle(Uri? uri) {
      if (routeOf(uri) case final route?) open(route);
    }

    try {
      await HomeWidget.setAppGroupId(NativeWidgetStore.appGroup);
      handle(await HomeWidget.initiallyLaunchedFromHomeWidget());
      HomeWidget.widgetClicked.listen(handle);
    } catch (e, stackTrace) {
      AppLog.error('Không nghe được thao tác bấm widget', e, stackTrace);
    }
  }
}
