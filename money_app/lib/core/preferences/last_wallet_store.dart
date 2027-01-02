import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Nhớ ví người dùng chọn gần nhất ở Sổ giao dịch, riêng cho từng tài khoản trên máy.
///
/// Phần lớn người dùng chỉ theo dõi một ví chính; bắt họ chọn lại mỗi lần mở sổ giao
/// dịch là thừa một thao tác mỗi ngày.
class LastWalletStore {
  /// Bản cũ dùng chung một khoá cho mọi tài khoản.
  static const String _sharedKey = 'last_selected_wallet_id';

  final SharedPreferences _prefs;

  LastWalletStore(this._prefs);

  String get _key => switch (_prefs.getString(StorageKeys.localDataOwner)) {
        final owner? => '$_sharedKey:$owner',
        null => _sharedKey,
      };

  /// Null nghĩa là đang xem gộp mọi ví.
  String? read() => _prefs.getString(_key) ?? _prefs.getString(_sharedKey);

  Future<void> write(String? walletId) async {
    final key = _key;
    if (key != _sharedKey) await _prefs.remove(_sharedKey);
    await (walletId == null ? _prefs.remove(key) : _prefs.setString(key, walletId));
  }

  /// Gọi trước khi đổi sang tài khoản khác: cất lựa chọn về đúng chủ, để họ đăng nhập lại là thấy
  /// ví cũ, còn người mới không dính ví của họ.
  Future<void> release() async {
    await write(read());
    await _prefs.remove(_sharedKey);
  }
}
