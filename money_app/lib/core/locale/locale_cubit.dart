import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../cubit/safe_cubit.dart';

/// Ngôn ngữ hiện tại của app. Không có lựa chọn "theo hệ điều hành" — người dùng chưa
/// từng tự chọn thì mặc định Tiếng Việt, ngôn ngữ chính của app.
///
/// Đây là cubit ở cấp app (đăng ký singleton, sống suốt vòng đời app), không phải cubit
/// theo màn hình như phần lớn cubit khác — đổi ngôn ngữ phải áp dụng ngay cho mọi màn
/// đang mở, không riêng gì màn Tài khoản nơi đặt nút bấm.
class LocaleCubit extends SafeCubit<Locale> {
  final SharedPreferences _prefs;

  LocaleCubit(this._prefs) : super(_readSaved(_prefs));

  static Locale _readSaved(SharedPreferences prefs) {
    final code = prefs.getString(StorageKeys.languageCode);
    return Locale(code ?? 'vi');
  }

  Future<void> setLocale(Locale locale) async {
    emit(locale);
    await _prefs.setString(StorageKeys.languageCode, locale.languageCode);
  }
}
