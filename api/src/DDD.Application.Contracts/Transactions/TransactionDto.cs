namespace DDD.Transactions;

public class TransactionDto
{
    public Guid Id { get; set; }
    public Guid WalletId { get; set; }
    public string? WalletName { get; set; }
    public Guid? CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public string? CategoryIcon { get; set; }
    public string? CategoryColor { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }

    /// <summary>1=Income, 2=Expense, 3=Debt, 4=TransferOut, 5=TransferIn</summary>
    public int TransactionType { get; set; }
    public string TransactionTypeName { get; set; } = string.Empty;

    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }

    /// <summary>Có giá trị ở cả hai vế của một lần chuyển tiền.</summary>
    public Guid? TransferGroupId { get; set; }
    public Guid? CounterWalletId { get; set; }
    public string? CounterWalletName { get; set; }

    public bool IsTransfer { get; set; }
    public bool IsRecurring { get; set; }
    public DateTime CreatedAt { get; set; }
}
