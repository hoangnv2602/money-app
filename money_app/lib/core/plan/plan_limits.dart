import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../network/api_service.dart';
import '../utils/app_log.dart';

/// Hạn mức của gói đang dùng, ánh xạ `PlanLimitsDto` của API.
class PlanLimits {
  /// Null = không giới hạn. Không tính ví người khác chia sẻ.
  final int? maxWallets;
  final bool canCreateExpenseCategory;

  const PlanLimits({required this.maxWallets, required this.canCreateExpenseCategory});

  /// Dùng khi máy chưa từng hỏi được server. Khớp `FreePlan` bên API.
  static const free = PlanLimits(maxWallets: 2, canCreateExpenseCategory: false);

  /// Khớp `FreePlan.MaxDevices` bên API.
  static const freeDevices = 2;

  factory PlanLimits.fromJson(Map<String, dynamic> json) => PlanLimits(
        maxWallets: json['maxWallets'] as int?,
        canCreateExpenseCategory: json['canCreateExpenseCategory'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'maxWallets': maxWallets,
        'canCreateExpenseCategory': canCreateExpenseCategory,
      };
}

/// Giữ hạn mức trong máy. Ví ghi vào SQLite trước rồi mới gửi lên, nên phải chặn được cả lúc
/// mất mạng: để server từ chối sau thì ví nằm lại trong máy mãi mà người dùng tưởng đã lưu.
class PlanLimitsStore {
  final SharedPreferences _prefs;
  final ApiService _api;

  PlanLimitsStore(this._prefs, this._api);

  PlanLimits get current {
    final saved = _prefs.getString(StorageKeys.planLimits);
    return saved == null
        ? PlanLimits.free
        : PlanLimits.fromJson(jsonDecode(saved) as Map<String, dynamic>);
  }

  /// Hỏi lại server; mất mạng thì trả hạn mức biết lần gần nhất.
  Future<PlanLimits> refresh() async {
    try {
      final response = await _api.get('/subscriptions/limits');
      final limits = PlanLimits.fromJson(response.data as Map<String, dynamic>);
      await _prefs.setString(StorageKeys.planLimits, jsonEncode(limits.toJson()));
    } catch (e) {
      AppLog.info('Chưa hỏi được hạn mức gói: $e');
    }
    return current;
  }

  Future<void> clear() => _prefs.remove(StorageKeys.planLimits);
}
