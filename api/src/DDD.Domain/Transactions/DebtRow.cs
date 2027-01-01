namespace DDD.Transactions;

/// <summary>Một khoản vay/nợ đã diễn ra, đủ để tính còn nợ nhau bao nhiêu.</summary>
public record DebtRow(
    string? Counterparty,
    string Currency,
    TransactionType Type,
    decimal Amount,
    DateTime Date,
    DateTime? DueDate,
    Guid WalletId);
