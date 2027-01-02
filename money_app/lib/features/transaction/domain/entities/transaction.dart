import 'package:equatable/equatable.dart';

import '../../../../core/utils/calendar_date.dart';
import '../../../../core/locale/app_text.dart';
import '../../../../core/locale/system_names.dart';
import '../../../../core/utils/category_look.dart';

/// Khớp với TransactionType phía API. transferOut/transferIn là hai vế của một lần
/// chuyển tiền giữa hai ví — bị loại khỏi mọi thống kê thu/chi. adjustmentIncrease/
/// adjustmentDecrease tương tự vậy — điều chỉnh số dư cho khớp thực tế, không phải thu
/// nhập hay chi tiêu thật.
enum TransactionType {
  income,
  expense,
  debt,
  transferOut,
  transferIn,
  debtOut,
  adjustmentIncrease,
  adjustmentDecrease,
}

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
      case TransactionType.adjustmentIncrease:
        return 7;
      case TransactionType.adjustmentDecrease:
        return 8;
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
      case 7:
        return TransactionType.adjustmentIncrease;
      case 8:
        return TransactionType.adjustmentDecrease;
      default:
        return TransactionType.expense;
    }
  }

  String get displayName {
    switch (this) {
      case TransactionType.income:
        return appText.filterIncome;
      case TransactionType.expense:
        return appText.filterExpense;
      case TransactionType.debt:
        return appText.typeDebt;
      case TransactionType.transferOut:
        return appText.typeTransferOut;
      case TransactionType.transferIn:
        return appText.typeTransferIn;
      case TransactionType.debtOut:
        return appText.typeDebt;
      case TransactionType.adjustmentIncrease:
      case TransactionType.adjustmentDecrease:
        return appText.balanceAdjustmentRow;
    }
  }

  /// Chuyển tiền chỉ dịch chuyển tiền trong nội bộ người dùng, không phải thu hay chi.
  bool get isTransfer =>
      this == TransactionType.transferOut || this == TransactionType.transferIn;

  /// Tiền rời khỏi ví. Trả nợ/cho vay cũng là tiền ra — bỏ sót nó thì khoản cho vay hiện
  /// dấu "+" màu xanh như một khoản thu.
  bool get isOutgoing => switch (this) {
        TransactionType.expense ||
        TransactionType.debtOut ||
        TransactionType.transferOut ||
        TransactionType.adjustmentDecrease =>
          true,
        TransactionType.income ||
        TransactionType.debt ||
        TransactionType.transferIn ||
        TransactionType.adjustmentIncrease =>
          false,
      };

  /// Đi vay, thu nợ, trả nợ, cho vay: những loại có người ở đầu bên kia.
  bool get isDebt => this == TransactionType.debt || this == TransactionType.debtOut;

  /// Điều chỉnh số dư — không phải thu nhập/chi tiêu thật, chỉ để số dư khớp thực tế.
  bool get isAdjustment =>
      this == TransactionType.adjustmentIncrease ||
      this == TransactionType.adjustmentDecrease;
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

  /// Người vay hoặc cho vay, chỉ có ở khoản vay/nợ.
  final String? counterparty;

  /// Ngày hẹn trả (ngày lịch).
  final DateTime? dueDate;
  final bool isRecurring;

  /// Ghép hai vế của cùng một lần chuyển tiền.
  final String? transferGroupId;

  /// Ví ở đầu bên kia của giao dịch chuyển tiền.
  final String? counterWalletId;
  final String? counterWalletName;

  /// Tên người ghi trong ví dùng chung; null = chính mình ghi.
  final String? createdByName;

  /// Ví này có khoản do người khác ghi, nên khoản của mình cũng phải nói rõ là của mình.
  final bool hasOtherRecorders;

  /// Không tính vào báo cáo, ngân sách và tổng thu/chi; số dư ví vẫn tính.
  final bool excludeFromReport;

  final String? eventId;

  /// Sửa, xoá được không. Trong ví người khác chia sẻ thì chỉ động được vào giao dịch do
  /// chính mình ghi, và chỉ khi được cho quyền ghi.
  final bool canEdit;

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
    this.counterparty,
    this.dueDate,
    this.isRecurring = false,
    this.transferGroupId,
    this.counterWalletId,
    this.counterWalletName,
    this.createdByName,
    this.hasOtherRecorders = false,
    this.excludeFromReport = false,
    this.eventId,
    this.canEdit = true,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final categoryName = json['categoryName'] as String?;
    final look = categoryName == null
        ? null
        : CategoryLook.of(
            categoryName, json['categoryIcon'] as String?, json['categoryColor'] as String?);

    return Transaction(
      id: json['id'] as String,
      walletId: json['walletId'] as String,
      walletName: json['walletName'] as String?,
      categoryId: json['categoryId'] as String?,
      categoryName: json['categoryName'] as String?,
      categoryIcon: look?.$1,
      categoryColor: look?.$2,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionTypeExtension.fromValue(json['transactionType'] as int),
      transactionDate: DateTime.parse(json['transactionDate'] as String),
      note: json['note'] as String?,
      counterparty: json['counterparty'] as String?,
      dueDate: switch (json['dueDate']) {
        final String date => CalendarDate.parse(date),
        _ => null,
      },
      isRecurring: json['isRecurring'] as bool? ?? false,
      transferGroupId: json['transferGroupId'] as String?,
      counterWalletId: json['counterWalletId'] as String?,
      counterWalletName: json['counterWalletName'] as String?,
      createdByName: json['createdByName'] as String?,
      excludeFromReport: json['excludeFromReport'] as bool? ?? false,
      eventId: json['eventId'] as String?,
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

  /// [created] vừa ghi xong chỉ có id của ví và danh mục; tên, icon thì giống hệt bản gốc.
  Transaction copiedAs(Transaction created) => Transaction(
        id: created.id,
        walletId: walletId,
        walletName: walletName,
        categoryId: categoryId,
        categoryName: categoryName,
        categoryIcon: categoryIcon,
        categoryColor: categoryColor,
        description: description,
        amount: amount,
        type: type,
        transactionDate: created.transactionDate,
        note: note,
        counterparty: counterparty,
        excludeFromReport: excludeFromReport,
        eventId: created.eventId,
        createdAt: created.createdAt,
      );

  bool get isTransfer => type.isTransfer;
  bool get isAdjustment => type.isAdjustment;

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
      return type == TransactionType.transferOut ? appText.transfer : appText.transferInTitle;
    }

    if (isAdjustment) return appText.balanceAdjustmentRow;

    final name = categoryName?.trim();
    if (name != null && name.isNotEmpty) return systemName(name);

    return description.isEmpty ? appText.navTransactionSingular : description;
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
  /// Điều người dùng tự ghi; null khi nó chỉ lặp lại [title].
  String? get noteText {
    final own = note?.trim() ?? '';
    final text = own.isNotEmpty || isTransfer ? own : description.trim();
    return text.isEmpty || (!isTransfer && text == title) ? null : text;
  }

  String? get subtitle {
    if (isTransfer) {
      final counter = counterWalletName?.trim();
      final parts = [
        if (counter != null && counter.isNotEmpty)
          type == TransactionType.transferOut ? appText.transferTo(counter) : appText.transferFrom(counter),
        ?noteText,
      ];

      return parts.isEmpty ? null : parts.join(' • ');
    }

    final parts = [
      if (type.isDebt) ?counterparty,
      ?noteText,
    ];

    return parts.isEmpty ? null : parts.join(' • ');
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
        counterparty,
        dueDate,
        isRecurring,
        transferGroupId,
        counterWalletId,
        counterWalletName,
        createdByName,
        hasOtherRecorders,
        excludeFromReport,
        eventId,
        canEdit,
        createdAt,
      ];
}

/// Tiền vào trừ tiền ra, tách riêng từng loại tiền: ngày có cả khoản USD lẫn VND mà cộng
/// thẳng thì ra một con số không thuộc loại nào.
Map<String, double> netByCurrency(
  Iterable<Transaction> transactions,
  String Function(Transaction) currencyOf,
) {
  final totals = <String, double>{};
  for (final tx in transactions) {
    final currency = currencyOf(tx);
    final signed = tx.type.isOutgoing ? -tx.amount : tx.amount;
    totals[currency] = (totals[currency] ?? 0) + signed;
  }
  return totals;
}
