/// Trùng với `CreateGoalRequest` bên api/src/DDD.Application.Contracts/Goals/.
class CreateGoalRequest {
  final String name;
  final String? description;

  /// Bỏ trống = mục tiêu chưa gắn ví, số tích luỹ sẽ là 0.
  final String? walletId;

  final double targetAmount;
  final DateTime? targetDate;

  const CreateGoalRequest({
    required this.name,
    this.description,
    this.walletId,
    required this.targetAmount,
    this.targetDate,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        if (description != null) 'description': description,
        if (walletId != null) 'walletId': walletId,
        'targetAmount': targetAmount,
        if (targetDate != null) 'targetDate': targetDate!.toIso8601String(),
      };
}
