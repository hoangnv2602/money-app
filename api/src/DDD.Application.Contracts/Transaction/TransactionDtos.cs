namespace DDD.Application.Contracts.Transaction;

public class TransactionDto
{
    public Guid Id { get; set; }
    public Guid BookId { get; set; }
    public Guid? WalletId { get; set; }
    public string? WalletName { get; set; }
    public Guid CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public string? CategoryIcon { get; set; }
    public string? CategoryColor { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; } // 1=Income, 2=Expense, 3=Debt
    public string TransactionTypeName { get; set; } = string.Empty;
    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }
    public string? Color { get; set; }
    public bool IsRecurring { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreateTransactionRequest
{
    public Guid BookId { get; set; }
    public Guid? WalletId { get; set; }
    public Guid CategoryId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }
    public string? Color { get; set; }
}

public class UpdateTransactionRequest
{
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? TransactionType { get; set; }
    public DateTime? TransactionDate { get; set; }
    public string? Note { get; set; }
    public string? Color { get; set; }
    public bool? IsActive { get; set; }
}