import '../entities/wallet.dart';

class WalletOrder {
  const WalletOrder._();

  /// Dời một ví trong [group] rồi trả về thứ tự mới của [all]. Màn danh sách chia ví thành
  /// nhóm, nên nhóm đang kéo chỉ đổi chỗ trong đúng những vị trí nó vốn chiếm.
  static List<Wallet> move(List<Wallet> all, List<Wallet> group, int from, int to) {
    final moved = [...group];
    moved.insert(to, moved.removeAt(from));

    final ids = {for (final w in group) w.id};
    final next = moved.iterator;
    return [
      for (final wallet in all)
        if (ids.contains(wallet.id)) (next..moveNext()).current else wallet,
    ];
  }
}
