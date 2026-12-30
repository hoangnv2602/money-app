import '../../domain/entities/wallet_invitation.dart';
import '../../domain/entities/wallet_share.dart';
import '../../domain/repositories/wallet_share_repository.dart';
import '../../domain/requests/create_wallet_share_request.dart';
import '../../domain/requests/update_wallet_share_request.dart';
import '../datasources/wallet_share_remote_datasource.dart';

class WalletShareRepositoryImpl implements WalletShareRepository {
  final WalletShareRemoteDataSource _remote;

  /// Chạy một lượt đồng bộ: đó là nơi duy nhất thêm và gỡ ví dùng chung khỏi máy. Hỏng thì
  /// thôi, lượt đồng bộ sau tự làm nốt, còn thao tác trên server đã xong rồi.
  final Future<void> Function() _sync;

  WalletShareRepositoryImpl(this._remote, this._sync);

  @override
  Future<List<WalletShare>> getShares(String walletId) => _remote.getShares(walletId);

  @override
  Future<void> invite(String walletId, CreateWalletShareRequest request) =>
      _remote.invite(walletId, request);

  @override
  Future<void> updatePermission(String shareId, UpdateWalletShareRequest request) =>
      _remote.updatePermission(shareId, request);

  @override
  Future<void> removeShare(String shareId) => _remote.removeShare(shareId);

  @override
  Future<List<WalletInvitation>> getInvitations() => _remote.getInvitations();

  @override
  Future<void> accept(String invitationId) async {
    await _remote.accept(invitationId);
    await _sync();
  }

  @override
  Future<void> decline(String invitationId) => _remote.removeShare(invitationId);

  @override
  Future<void> leave(String walletId) async {
    await _remote.leave(walletId);
    await _sync();
  }
}
