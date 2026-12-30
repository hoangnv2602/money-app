import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../cubit/safe_cubit.dart';

/// Giao diện sáng/tối người dùng chọn. Chưa chọn bao giờ thì là sáng: app từ trước tới
/// nay chỉ có giao diện sáng, tự đổi theo máy sẽ làm người đang dùng bất ngờ.
class ThemeModeCubit extends SafeCubit<ThemeMode> {
  final SharedPreferences _prefs;

  ThemeModeCubit(this._prefs) : super(_readSaved(_prefs));

  static ThemeMode _readSaved(SharedPreferences prefs) {
    final saved = prefs.getString(StorageKeys.themeMode);
    return ThemeMode.values.where((m) => m.name == saved).firstOrNull ?? ThemeMode.light;
  }

  Future<void> setMode(ThemeMode mode) async {
    emit(mode);
    await _prefs.setString(StorageKeys.themeMode, mode.name);
  }
}
