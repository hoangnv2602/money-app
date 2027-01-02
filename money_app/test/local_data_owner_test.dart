import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/database/local_data_owner.dart';
import 'package:money_app/core/preferences/last_wallet_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hai người dùng chung một máy không được thấy tiền của nhau.
void main() {
  late AppDatabase db;
  late SharedPreferences prefs;
  late LastWalletStore lastWallet;
  late LocalDataOwner owner;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    lastWallet = LastWalletStore(prefs);
    owner = LocalDataOwner(db, prefs, lastWallet);
  });

  tearDown(() => db.close());

  Future<void> addWallet() => db
      .into(db.walletsTable)
      .insert(WalletsTableCompanion.insert(walletId: 'w-1', name: 'Ví của A'));

  Future<int> walletCount() async => (await db.select(db.walletsTable).get()).length;

  test('người khác đăng nhập thì dữ liệu cũ bị xoá sạch', () async {
    await owner.claim('a');
    await addWallet();
    await lastWallet.write('w-1');

    await owner.claim('b');

    expect(await walletCount(), 0);
    expect(lastWallet.read(), isNull);
  });

  test('đăng nhập tài khoản khác rồi quay lại thì vẫn thấy ví mình đã chọn', () async {
    await owner.claim('a');
    await lastWallet.write('w-1');
    await owner.claim('b');
    await lastWallet.write('w-2');

    await owner.claim('a');
    expect(lastWallet.read(), 'w-1');
    await owner.claim('b');
    expect(lastWallet.read(), 'w-2');
  });

  test('ví bản cũ đã nhớ vẫn còn sau khi nâng cấp, và chọn Tất cả ví thì bỏ hẳn', () async {
    await prefs.setString('last_selected_wallet_id', 'w-1');
    await owner.adopt('a');
    expect(lastWallet.read(), 'w-1');

    await lastWallet.write(null);
    expect(lastWallet.read(), isNull);
  });

  test('xoá tài khoản thì quên luôn ví đã chọn', () async {
    await owner.claim('a');
    await lastWallet.write('w-1');
    await owner.wipe();
    await owner.claim('a');
    expect(lastWallet.read(), isNull);
  });

  test('đúng người đó đăng nhập lại thì giữ nguyên, kể cả thứ chưa gửi lên', () async {
    await owner.claim('a');
    await addWallet();

    await owner.claim('a');

    expect(await walletCount(), 1);
  });

  test('bản cũ chưa ghi chủ dữ liệu: phiên còn sống thì nhận, không xoá', () async {
    await addWallet();

    await owner.adopt('a');
    await owner.claim('a');
    expect(await walletCount(), 1);

    await owner.claim('b');
    expect(await walletCount(), 0);
  });

  test('bản cũ đã đăng xuất: không biết của ai thì xoá', () async {
    await addWallet();
    await owner.claim('b');
    expect(await walletCount(), 0);
  });

  test('xoá dữ liệu không đụng tới cài đặt của máy', () async {
    await owner.wipe();
    expect(prefs.getString('theme_mode'), 'dark');
  });
}
