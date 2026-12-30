import 'package:equatable/equatable.dart';

import 'wallet_share.dart';

/// Lời mời dùng chung ví đang chờ mình trả lời.
class WalletInvitation extends Equatable {
  final String id;
  final String walletName;
  final String ownerName;
  final String ownerEmail;
  final WalletSharePermission permission;

  const WalletInvitation({
    required this.id,
    required this.walletName,
    required this.ownerName,
    required this.ownerEmail,
    required this.permission,
  });

  factory WalletInvitation.fromJson(Map<String, dynamic> json) => WalletInvitation(
        id: json['id'] as String,
        walletName: json['walletName'] as String? ?? '',
        ownerName: json['ownerName'] as String? ?? '',
        ownerEmail: json['ownerEmail'] as String? ?? '',
        permission: WalletSharePermission.fromValue(json['permission'] as int?),
      );

  @override
  List<Object?> get props => [id, walletName, ownerName, ownerEmail, permission];
}
