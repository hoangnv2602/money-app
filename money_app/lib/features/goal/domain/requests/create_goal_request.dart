/// Trùng với `CreateGoalRequest` bên api/src/DDD.Application.Contracts/Goals/.
/// Mọi mốc thời gian gửi lên API đều phải là UTC.
///
/// Chuẩn hoá ngay trong `toJson` chứ không tin chỗ gọi: Postgres dùng
/// `timestamp with time zone`, và Npgsql từ chối `DateTime` có `Kind=Unspecified` —
/// gửi giờ địa phương là API nổ `DbUpdateException` ngay khi lưu. Đã xảy ra thật ở màn
/// chuyển tiền, nơi ngày lấy thẳng từ `DateTime.now()`.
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
        if (targetDate != null) 'targetDate': targetDate!.toUtc().toIso8601String(),
      };
}
