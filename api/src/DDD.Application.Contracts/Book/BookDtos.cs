namespace DDD.Application.Contracts.Book;

public class BookDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string Color { get; set; } = string.Empty;
    public string Icon { get; set; } = string.Empty;
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class BookTransactionDto
{
    public Guid Id { get; set; }
    public Guid BookId { get; set; }
    public Guid? WalletId { get; set; }
    public Guid CategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }
    public string? Color { get; set; }
    public bool IsRecurring { get; set; }
    public Guid? RecurringRuleId { get; set; }
}

public class CreateBookRequest
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string Color { get; set; } = "#2563EB";
    public string Icon { get; set; } = "book";
    public bool IsDefault { get; set; }
}

public class UpdateBookRequest
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public string? Color { get; set; }
    public string? Icon { get; set; }
    public bool? IsDefault { get; set; }
    public bool? IsActive { get; set; }
}

public class CreateBookTransactionRequest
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
    public bool IsRecurring { get; set; } = false;
    public Guid? RecurringRuleId { get; set; }
}

public class UpdateBookTransactionRequest
{
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? TransactionType { get; set; }
    public DateTime? TransactionDate { get; set; }
    public string? Note { get; set; }
    public string? Color { get; set; }
}