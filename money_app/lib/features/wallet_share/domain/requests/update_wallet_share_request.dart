import '../entities/wallet_share.dart';

class UpdateWalletShareRequest {
  final WalletSharePermission permission;

  const UpdateWalletShareRequest({required this.permission});

  Map<String, dynamic> toJson() => {'permission': permission.value};
}
