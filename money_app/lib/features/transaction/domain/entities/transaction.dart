import 'package:equatable/equatable.dart';

/// Khớp với TransactionType phía API. transferOut/transferIn là hai vế của một lần
/// chuyển tiền giữa hai ví — bị loại khỏi mọi thống kê thu/chi.
enum TransactionType { income, expense, debt, transferOut, transferIn, debtOut }

extension TransactionTypeExtension on TransactionType {
  int get value {
    switch (this) {
      case TransactionType.income:
        return 1;
      case TransactionType.expense:
        return 2;
      case TransactionType.debt:
        return 3;
      case TransactionType.transferOut:
        return 4;
      case TransactionType.transferIn:
        return 5;
      case TransactionType.debtOut:
        return 6;
    }
  }

  static TransactionType fromValue(int value) {
    switch (value) {
      case 1:
        return TransactionType.income;
      case 2:
        return TransactionType.expense;
      case 3:
        return TransactionType.debt;
      case 4:
        return TransactionType.transferOut;
      case 5:
        return TransactionType.transferIn;
      case 6:
        return TransactionType.debtOut;
      default:
        return TransactionType.expense;
    }
  }

  String get displayName {
    switch (this) {
      case TransactionType.income:
        return 'Thu nhập';
      case TransactionType.expense:
        return 'Chi tiêu';
      case TransactionType.debt:
        return 'Vay/Nợ';
      case TransactionType.transferOut:
        return 'Chuyển đi';
      case TransactionType.transferIn:
        return 'Nhận về';
      case TransactionType.debtOut:
        return 'Vay/Nợ';
    }
  }

  /// Chuyển tiền chỉ dịch chuyển tiền trong nội bộ người dùng, không phải thu hay chi.
  bool get isTransfer =>
      this == TransactionType.transferOut || this == TransactionType.transferIn;
}

class Transaction extends Equatable {
  final String id;

  /// Giao dịch luôn thuộc một ví. Trước đây thuộc "sổ" (book) — khái niệm đã bỏ.
  final String walletId;
  final String? walletName;

  /// Null với hai vế chuyển tiền: chuyển tiền không có danh mục.
  final String? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String description;
  final double amount;
  final TransactionType type;
  final DateTime transactionDate;
  final String? note;
  final bool isRecurring;

  /// Ghép hai vế của cùng một lần chuyển tiền.
  final String? transferGroupId;

  /// Ví ở đầu bên kia của giao dịch chuyển tiền.
  final String? counterWalletId;
  final String? counterWalletName;

  final DateTime createdAt;

  const Transaction({
    required this.id,
    required this.walletId,
    this.walletName,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.description,
    required this.amount,
    required this.type,
    required this.transactionDate,
    this.note,
    this.isRecurring = false,
    this.transferGroupId,
    this.counterWalletId,
    this.counterWalletName,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      walletId: json['walletId'] as String,
      walletName: json['walletName'] as String?,
      categoryId: json['categoryId'] as String?,
      categoryName: json['categoryName'] as String?,
      categoryIcon: json['categoryIcon'] as String?,
      categoryColor: json['categoryColor'] as String?,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionTypeExtension.fromValue(json['transactionType'] as int),
      transactionDate: DateTime.parse(json['transactionDate'] as String),
      note: json['note'] as String?,
      isRecurring: json['isRecurring'] as bool? ?? false,
      transferGroupId: json['transferGroupId'] as String?,
      counterWalletId: json['counterWalletId'] as String?,
      counterWalletName: json['counterWalletName'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'walletId': walletId,
      'categoryId': categoryId,
      'description': description,
      'amount': amount,
      'transactionType': type.value,
      'transactionDate': transactionDate.toUtc().toIso8601String(),
      'note': note,
    };
  }

  bool get isTransfer => type.isTransfer;

  /// Dòng chính của một dòng giao dịch: **tên danh mục**.
  ///
  /// Không dùng [description] vì nó thường chính là ghi chú người dùng gõ, mà ghi chú
  /// đã nằm ở dòng nhỏ bên dưới — hiện cả hai chỗ là lặp lại một câu hai lần.
  ///
  /// Chuyển tiền không có danh mục nên dùng nhãn theo chiều tiền, và **không** đọc
  /// [description]: chuỗi đó do server sinh ("Chuyển tiền: Tiền mặt → Momo"), nhét cả
  /// tên hai ví vào dòng tiêu đề làm nó dài và lặp với dòng nhỏ bên dưới. Suy từ loại
  /// nên dòng cũ trong máy cũng hiện đúng, không cần vá dữ liệu.
  String get title {
    if (isTransfer) {
      return type == TransactionType.transferOut ? 'Chuyển tiền' : 'Nhận tiền';
    }

    final name = categoryName?.trim();
    if (name != null && name.isNotEmpty) return name;

    return description.isEmpty ? 'Giao dịch' : description;
  }

  /// Dòng phụ: ghi chú người dùng gõ. Null khi không có gì để nói thêm.
  ///
  /// Bỏ qua ghi chú trùng y hệt [title] — dữ liệu cũ được ghi khi form còn nhét ghi chú
  /// vào cả hai trường.
  ///
  /// Với chuyển tiền, thứ người dùng cần biết là **ví bên kia**: chuyển đi thì đến đâu,
  /// nhận về thì từ đâu. Có tiền tố "Đến"/"Từ" vì ở chế độ xem gộp mọi ví, dòng nhỏ còn
  /// kèm cả tên ví của chính giao dịch — hai tên ví cạnh nhau mà không nói rõ cái nào
  /// là cái nào thì đọc không ra.
  String? get subtitle {
    if (isTransfer) {
      final counter = counterWalletName?.trim();
      final parts = [
        if (counter != null && counter.isNotEmpty)
          type == TransactionType.transferOut ? 'Đến $counter' : 'Từ $counter',
        if (note?.trim().isNotEmpty ?? false) note!.trim(),
      ];

      return parts.isEmpty ? null : parts.join(' • ');
    }

    final text = (note?.trim().isNotEmpty ?? false) ? note!.trim() : description.trim();
    if (text.isEmpty || text == title) return null;

    return text;
  }

  @override
  List<Object?> get props => [
        id,
        walletId,
        walletName,
        categoryId,
        categoryName,
        categoryIcon,
        categoryColor,
        description,
        amount,
        type,
        transactionDate,
        note,
        isRecurring,
        transferGroupId,
        counterWalletId,
        counterWalletName,
        createdAt,
      ];
}