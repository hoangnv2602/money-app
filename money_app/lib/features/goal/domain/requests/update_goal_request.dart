/// Trùng với `UpdateGoalRequest` bên api/src/DDD.Application.Contracts/Goals/.
///
/// Trường nào null là "không đổi".
/// Mọi mốc thời gian gửi lên API đều phải là UTC.
///
/// Chuẩn hoá ngay trong `toJson` chứ không tin chỗ gọi: Postgres dùng
/// `timestamp with time zone`, và Npgsql từ chối `DateTime` có `Kind=Unspecified` —
/// gửi giờ địa phương là API nổ `DbUpdateException` ngay khi lưu. Đã xảy ra thật ở màn
/// chuyển tiền, nơi ngày lấy thẳng từ `DateTime.now()`.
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
        if (targetDate != null) 'targetDate': targetDate!.toUtc().toIso8601String(),
        if (status != null) 'status': status,
        if (isActive != null) 'isActive': isActive,
      };
}
