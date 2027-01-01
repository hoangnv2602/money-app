namespace DDD.Transactions;

/// <param name="CreatorId">Người ghi; giao dịch cũ không lưu người ghi thì là chủ ví.</param>
public record ReportRow(Guid? CategoryId, TransactionType Type, Guid CreatorId, decimal Amount);
