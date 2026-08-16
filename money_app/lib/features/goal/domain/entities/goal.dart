import 'package:equatable/equatable.dart';

/// Mục tiêu tiết kiệm. Số đã tích luỹ do server tính từ số dư ví gắn kèm — client
/// không tự cộng để tránh lệch với ví.
class Goal extends Equatable {
  final String id;
  final String name;
  final String? description;

  /// Ví dùng để tích luỹ; null = chưa gắn ví.
  final String? walletId;
  final String? walletName;

  final String currency;
  final double targetAmount;
  final double currentAmount;
  final double remainingAmount;
  final double progressPercent;

  final DateTime? targetDate;

  /// Số ngày còn lại; âm là đã quá hạn, null là không đặt hạn.
  final int? daysLeft;

  /// Cần để dành mỗi tháng để kịp hạn; null khi không đặt hạn hoặc đã đạt.
  final double? monthlyContributionNeeded;

  /// 1=Đang thực hiện, 2=Hoàn thành, 3=Quá hạn, 4=Đã huỷ
  final int status;
  final String statusName;

  final bool isActive;

  const Goal({
    required this.id,
    required this.name,
    this.description,
    this.walletId,
    this.walletName,
    this.currency = 'VND',
    required this.targetAmount,
    this.currentAmount = 0,
    this.remainingAmount = 0,
    this.progressPercent = 0,
    this.targetDate,
    this.daysLeft,
    this.monthlyContributionNeeded,
    this.status = 1,
    this.statusName = '',
    this.isActive = true,
  });

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      walletId: json['walletId'] as String?,
      walletName: json['walletName'] as String?,
      currency: json['currency'] as String? ?? 'VND',
      targetAmount: (json['targetAmount'] as num).toDouble(),
      currentAmount: (json['currentAmount'] as num?)?.toDouble() ?? 0,
      remainingAmount: (json['remainingAmount'] as num?)?.toDouble() ?? 0,
      progressPercent: (json['progressPercent'] as num?)?.toDouble() ?? 0,
      targetDate: json['targetDate'] != null
          ? DateTime.parse(json['targetDate'] as String)
          : null,
      daysLeft: json['daysLeft'] as int?,
      monthlyContributionNeeded:
          (json['monthlyContributionNeeded'] as num?)?.toDouble(),
      status: json['status'] as int? ?? 1,
      statusName: json['statusName'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  bool get isCompleted => status == 2;
  bool get isExpired => status == 3;
  bool get isCancelled => status == 4;

  @override
  List<Object?> get props => [id, name, targetAmount, currentAmount, status, targetDate];
}
