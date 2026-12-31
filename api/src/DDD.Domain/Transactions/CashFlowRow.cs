namespace DDD.Transactions;

/// <summary>Tổng của một loại giao dịch trong một loại tiền. Dấu nằm ở <paramref name="Type"/>.</summary>
public record CashFlowRow(string Currency, TransactionType Type, bool Excluded, decimal Amount, int Count);

/// <param name="Day">Ngày theo giờ Việt Nam.</param>
public record DailyFlowRow(DateOnly Day, string Currency, TransactionType Type, decimal Amount, int Count);
