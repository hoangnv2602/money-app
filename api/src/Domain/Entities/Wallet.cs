using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Wallet entity - belongs to Customer (app users)
/// </summary>
public class Wallet : DeletionAuditedEntity
{
    public int CustomerId { get; set; }
    public string Name { get; set; } = string.Empty;
    public decimal Balance { get; set; }
    public string Currency { get; set; } = "VND";
    public string? IconUrl { get; set; }
    public string? Color { get; set; }
    public bool IsDefault { get; set; }
    
    // Navigation
    public Customer Customer { get; set; } = null!;
    public ICollection<Transaction> Transactions { get; set; } = new List<Transaction>();
}