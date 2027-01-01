import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../cubit/safe_cubit.dart';
import '../../l10n/app_localizations.dart';
import 'device_locale.dart';

/// Ngôn ngữ hiện tại của app. Người dùng chưa tự chọn thì theo máy: app không có thứ tiếng
/// của máy thì ra tiếng Anh.
///
/// Đây là cubit ở cấp app (đăng ký singleton, sống suốt vòng đời app), không phải cubit
/// theo màn hình như phần lớn cubit khác — đổi ngôn ngữ phải áp dụng ngay cho mọi màn
/// đang mở, không riêng gì màn Tài khoản nơi đặt nút bấm.
class LocaleCubit extends SafeCubit<Locale> {
  final SharedPreferences _prefs;

  LocaleCubit(this._prefs) : super(_readSaved(_prefs));

  static Locale _readSaved(SharedPreferences prefs) {
    final saved = prefs.getString(StorageKeys.languageCode);
    return _supported(saved == null ? DeviceLocale.current : _parse(saved)) ?? const Locale('en');
  }

  static Locale _parse(String tag) {
    final [language, ...script] = tag.split('-');
    return Locale.fromSubtags(languageCode: language, scriptCode: script.firstOrNull);
  }

  static Locale? _supported(Locale locale) {
    final isTraditional = locale.languageCode == 'zh' &&
        (locale.scriptCode == 'Hant' ||
            locale.scriptCode == null && const {'TW', 'HK', 'MO'}.contains(locale.countryCode));
    return AppLocalizations.supportedLocales
        .where((l) => l.languageCode == locale.languageCode && (l.scriptCode == 'Hant') == isTraditional)
        .firstOrNull;
  }

  Future<void> setLocaleTag(String tag) => setLocale(_parse(tag));

  Future<void> setLocale(Locale locale) async {
    emit(locale);
    await _prefs.setString(StorageKeys.languageCode, locale.toLanguageTag());
  }
}
