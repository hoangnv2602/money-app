namespace DDD.Transactions;

/// <summary>Kết quả một lần chuyển tiền: hai vế đã ghi.</summary>
public class TransferDto
{
    public Guid TransferGroupId { get; set; }
    public TransactionDto Outgoing { get; set; } = new();
    public TransactionDto Incoming { get; set; } = new();
}
