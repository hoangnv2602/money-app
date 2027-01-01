part of 'bank_inbox_cubit.dart';

class BankInboxState extends Equatable {
  final List<BankItem> items;

  /// Khoản mà sổ đã có một giao dịch giống hệt trong ngày.
  final Set<String> recordedIds;
  final bool canRead;
  final bool isReading;
  final bool isLoading;
  final String? error;

  const BankInboxState({
    this.items = const [],
    this.recordedIds = const {},
    this.canRead = false,
    this.isReading = false,
    this.isLoading = true,
    this.error,
  });

  @override
  List<Object?> get props => [items, recordedIds, canRead, isReading, isLoading, error];
}
