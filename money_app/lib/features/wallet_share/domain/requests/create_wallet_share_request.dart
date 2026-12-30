import '../entities/wallet_share.dart';

class CreateWalletShareRequest {
  final String email;
  final WalletSharePermission permission;

  const CreateWalletShareRequest({required this.email, required this.permission});

  Map<String, dynamic> toJson() => {'email': email.trim(), 'permission': permission.value};
}
