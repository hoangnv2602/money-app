namespace DDD.Application.Contracts.Wallet;

public class WalletDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public string Name { get; set; } = string.Empty;
    public decimal Balance { get; set; }
    public string Currency { get; set; } = "VND";
    public string Color { get; set; } = string.Empty;
    public int WalletType { get; set; }
    public string? BankName { get; set; }
    public decimal? GoalAmount { get; set; }
    public DateTime? EndDate { get; set; }
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public bool ExcludeFromTotal { get; set; }
}

public class WalletTransactionDto
{
    public Guid Id { get; set; }
    public Guid WalletId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public Guid? RelatedWalletId { get; set; }
    public decimal? TransferAmount { get; set; }
    public string? Note { get; set; }
    public DateTime TransactionDate { get; set; }
}

public class CreateWalletRequest
{
    public string Name { get; set; } = string.Empty;
    public string Currency { get; set; } = "VND";
    public string Color { get; set; } = "#2563EB";
    public int WalletType { get; set; }
    public string? BankName { get; set; }
    public decimal? GoalAmount { get; set; }
    public DateTime? EndDate { get; set; }
    public decimal InitialBalance { get; set; } = 0;
    public bool IsDefault { get; set; }
    public bool ExcludeFromTotal { get; set; }
}

public class UpdateWalletRequest
{
    public string? Name { get; set; }
    public string? Color { get; set; }
    public bool? IsDefault { get; set; }
    public bool? IsActive { get; set; }
}

public class CreateWalletTransactionRequest
{
    public Guid WalletId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public Guid? RelatedWalletId { get; set; }
    public decimal? TransferAmount { get; set; }
    public string? Note { get; set; }
    public DateTime TransactionDate { get; set; }
}