/// Trùng với `UpdateGoalRequest` bên api/src/DDD.Application.Contracts/Goals/.
///
/// Trường nào null là "không đổi".
class UpdateGoalRequest {
  final String? name;
  final String? description;
  final String? walletId;
  final double? targetAmount;
  final DateTime? targetDate;

  /// 1=Đang thực hiện, 2=Hoàn thành, 3=Quá hạn, 4=Đã huỷ.
  final int? status;

  final bool? isActive;

  const UpdateGoalRequest({
    this.name,
    this.description,
    this.walletId,
    this.targetAmount,
    this.targetDate,
    this.status,
    this.isActive,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (walletId != null) 'walletId': walletId,
        if (targetAmount != null) 'targetAmount': targetAmount,
        if (targetDate != null) 'targetDate': targetDate!.toIso8601String(),
        if (status != null) 'status': status,
        if (isActive != null) 'isActive': isActive,
      };
}
