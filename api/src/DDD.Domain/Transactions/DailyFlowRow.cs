namespace DDD.Transactions;

/// <param name="Day">Ngày theo giờ Việt Nam.</param>
public record DailyFlowRow(DateOnly Day, string Currency, TransactionType Type, decimal Amount, int Count);
