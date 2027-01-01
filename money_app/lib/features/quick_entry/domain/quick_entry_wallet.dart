import '../../wallet/domain/entities/wallet.dart';

/// Ví sẽ ghi vào khi câu có nói loại tiền. Bản sao của `walletFor` trong `quickEntry.ts` bên web.
///
/// Khác loại tiền với ví đang chọn thì sang ví có loại tiền đó; không có, hoặc người dùng đã tự chọn ví ([keep]), thì
/// `from` là loại tiền cần quy đổi. [home] là loại tiền của nước người dùng: "\$" gõ ở Canada là đô la Canada.
({Wallet wallet, String? from}) walletForCurrency(
  List<String> typed, {
  required Wallet current,
  required List<Wallet> wallets,
  required bool keep,
  required String home,
}) {
  if (typed.isEmpty || typed.contains(current.currency)) return (wallet: current, from: null);

  final ordered = [if (typed.contains(home)) home, ...typed];
  if (!keep) {
    for (final code in ordered) {
      final matches = wallets.where((w) => w.currency == code);
      final match = matches.where((w) => w.isDefault).firstOrNull ?? matches.firstOrNull;
      if (match != null) return (wallet: match, from: null);
    }
  }
  return (wallet: current, from: ordered.first);
}
