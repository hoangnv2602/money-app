import 'package:equatable/equatable.dart';

class AssistantStatus extends Equatable {
  /// False khi máy chủ chưa bật AI; app ẩn hết lối vào.
  final bool isAvailable;
  final bool isPremium;
  final bool hasConsented;
  final int receiptsLeft;
  final int questionsLeft;

  const AssistantStatus({
    this.isAvailable = false,
    this.isPremium = false,
    this.hasConsented = false,
    this.receiptsLeft = 0,
    this.questionsLeft = 0,
  });

  factory AssistantStatus.fromJson(Map<String, dynamic> json) => AssistantStatus(
        isAvailable: json['isAvailable'] as bool? ?? false,
        isPremium: json['isPremium'] as bool? ?? false,
        hasConsented: json['hasConsented'] as bool? ?? false,
        receiptsLeft: json['receiptsLeft'] as int? ?? 0,
        questionsLeft: json['questionsLeft'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [isAvailable, isPremium, hasConsented, receiptsLeft, questionsLeft];
}
