namespace DDD.Transactions;

/// <summary>Tổng của một loại giao dịch trong một loại tiền. Dấu nằm ở <paramref name="Type"/>.</summary>
public record CashFlowRow(string Currency, TransactionType Type, bool Excluded, decimal Amount, int Count);
