part of 'plan_purchase_cubit.dart';

class PlanPurchaseState extends Equatable {
  /// Giá theo mã gói. Gói không có ở đây là chưa mua được.
  final Map<String, String> prices;
  final bool isBusy;

  /// Câu báo của lần mua hay khôi phục vừa rồi.
  final String? message;

  /// Tăng mỗi lần có gói được mở, để màn đang hiện biết mà tải lại.
  final int openedCount;

  const PlanPurchaseState({
    this.prices = const {},
    this.isBusy = false,
    this.message,
    this.openedCount = 0,
  });

  /// Bắt đầu việc mới thì câu báo cũ luôn bị bỏ.
  PlanPurchaseState copyWith({Map<String, String>? prices, bool? isBusy}) => PlanPurchaseState(
        prices: prices ?? this.prices,
        isBusy: isBusy ?? this.isBusy,
        openedCount: openedCount,
      );

  @override
  List<Object?> get props => [prices, isBusy, message, openedCount];
}
