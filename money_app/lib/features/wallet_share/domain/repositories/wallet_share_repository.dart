import '../entities/wallet_invitation.dart';
import '../entities/wallet_share.dart';
import '../requests/create_wallet_share_request.dart';
import '../requests/update_wallet_share_request.dart';

/// Chia sẻ ví luôn cần mạng: cho ai xem tiền của mình không phải thứ xếp hàng gửi sau.
abstract class WalletShareRepository {
  /// Những người đã được mời vào một ví của mình.
  Future<List<WalletShare>> getShares(String walletId);
  Future<void> invite(String walletId, CreateWalletShareRequest request);
  Future<void> updatePermission(String shareId, UpdateWalletShareRequest request);
  Future<void> removeShare(String shareId);

  /// Lời mời đang chờ mình trả lời.
  Future<List<WalletInvitation>> getInvitations();

  /// Đồng ý rồi tải luôn ví và lịch sử của nó về máy.
  Future<void> accept(String invitationId);
  Future<void> decline(String invitationId);

  /// Tự rời ví người khác chia sẻ, và xoá dữ liệu của ví đó khỏi máy.
  Future<void> leave(String walletId);
}
