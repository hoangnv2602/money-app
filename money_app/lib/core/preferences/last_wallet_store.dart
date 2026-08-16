import 'package:shared_preferences/shared_preferences.dart';

/// Nhớ ví người dùng xem gần nhất.
///
/// Phần lớn người dùng chỉ theo dõi một ví chính; bắt họ chọn lại mỗi lần mở sổ giao
/// dịch là thừa một thao tác mỗi ngày.
class LastWalletStore {
  static const String _key = 'last_selected_wallet_id';

  final SharedPreferences _prefs;

  LastWalletStore(this._prefs);

  /// Null nghĩa là đang xem gộp mọi ví.
  String? read() => _prefs.getString(_key);

  Future<void> write(String? walletId) =>
      walletId == null ? _prefs.remove(_key) : _prefs.setString(_key, walletId);
}
