namespace DDD.Application.Contracts.RecurringTransaction;

public class RecurringTransactionDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public Guid? BookId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public int Frequency { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public DateTime? NextExecutionDate { get; set; }
    public bool IsActive { get; set; }
}

public class CreateRecurringTransactionRequest
{
    public Guid CustomerId { get; set; }
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public Guid? BookId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public int Frequency { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
}

public class UpdateRecurringTransactionRequest
{
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? Frequency { get; set; }
    public DateTime? EndDate { get; set; }
    public bool? IsActive { get; set; }
}