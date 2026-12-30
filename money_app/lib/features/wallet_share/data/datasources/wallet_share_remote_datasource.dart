import '../../../../core/network/api_service.dart';
import '../../domain/entities/wallet_invitation.dart';
import '../../domain/entities/wallet_share.dart';
import '../../domain/requests/create_wallet_share_request.dart';
import '../../domain/requests/update_wallet_share_request.dart';

abstract class WalletShareRemoteDataSource {
  Future<List<WalletShare>> getShares(String walletId);
  Future<void> invite(String walletId, CreateWalletShareRequest request);
  Future<void> updatePermission(String shareId, UpdateWalletShareRequest request);
  Future<void> removeShare(String shareId);
  Future<List<WalletInvitation>> getInvitations();
  Future<void> accept(String invitationId);
  Future<void> leave(String walletId);
}

class WalletShareRemoteDataSourceImpl implements WalletShareRemoteDataSource {
  final ApiService _apiService;

  WalletShareRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<WalletShare>> getShares(String walletId) async {
    final response = await _apiService.get('/wallets/$walletId/shares');
    return [
      for (final json in response.data as List)
        WalletShare.fromJson(json as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> invite(String walletId, CreateWalletShareRequest request) =>
      _apiService.post('/wallets/$walletId/shares', data: request.toJson());

  @override
  Future<void> updatePermission(String shareId, UpdateWalletShareRequest request) =>
      _apiService.put('/wallet-shares/$shareId', data: request.toJson());

  @override
  Future<void> removeShare(String shareId) => _apiService.delete('/wallet-shares/$shareId');

  @override
  Future<List<WalletInvitation>> getInvitations() async {
    final response = await _apiService.get('/wallet-shares/invitations');
    return [
      for (final json in response.data as List)
        WalletInvitation.fromJson(json as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> accept(String invitationId) =>
      _apiService.post('/wallet-shares/$invitationId/accept');

  @override
  Future<void> leave(String walletId) => _apiService.delete('/wallets/$walletId/shares/mine');
}
