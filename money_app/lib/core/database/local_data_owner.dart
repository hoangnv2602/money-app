import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../preferences/last_wallet_store.dart';
import 'app_database.dart';

/// Nhớ dữ liệu trong máy là của tài khoản nào.
///
/// Đăng xuất không xoá SQLite, vì trong đó có thể còn giao dịch ghi lúc mất mạng chưa kịp
/// gửi lên. Nhưng nếu người đăng nhập kế tiếp là tài khoản khác mà vẫn để nguyên thì họ
/// thấy tiền của người trước, và mốc đồng bộ cũ khiến dữ liệu của chính họ không tải về.
class LocalDataOwner {
  final AppDatabase _database;
  final SharedPreferences _prefs;
  final LastWalletStore _lastWallet;

  /// Dọn những gì của tài khoản nằm ngoài SQLite, như mã PIN khoá app.
  final Future<void> Function()? onWiped;

  LocalDataOwner(this._database, this._prefs, this._lastWallet, {this.onWiped});

  /// Gọi khi vừa đăng nhập: dữ liệu không chắc là của [customerId] thì xoá trước đã.
  Future<void> claim(String customerId) async {
    if (_prefs.getString(StorageKeys.localDataOwner) == customerId) return;
    await _lastWallet.release();
    await _clear();
    await _prefs.setString(StorageKeys.localDataOwner, customerId);
  }

  /// Gọi khi mở lại app với phiên có sẵn. Máy nâng cấp từ bản cũ chưa ghi chủ dữ liệu,
  /// mà phiên còn sống thì dữ liệu chắc chắn là của người này.
  Future<void> adopt(String customerId) async {
    if (_prefs.getString(StorageKeys.localDataOwner) == null) {
      await _prefs.setString(StorageKeys.localDataOwner, customerId);
    }
  }

  /// Xoá mọi thứ thuộc về tài khoản: dữ liệu, hàng đợi gửi lên và mốc đồng bộ.
  /// Cài đặt hiển thị (ngôn ngữ, giao diện...) là của máy nên giữ lại.
  Future<void> wipe() async {
    await _lastWallet.write(null);
    await _clear();
  }

  Future<void> _clear() async {
    await _database.transaction(() async {
      for (final table in _database.allTables) {
        await _database.delete(table).go();
      }
    });
    await _prefs.remove(StorageKeys.localDataOwner);
    await onWiped?.call();
  }
}
