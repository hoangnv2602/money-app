namespace DDD.Transactions;

/// <param name="Day">Ngày theo giờ Việt Nam.</param>
public record DailyCashFlowRow(DateOnly Day, TransactionType Type, decimal Amount);
