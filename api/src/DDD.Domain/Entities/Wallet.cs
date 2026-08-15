using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace DDD.Domain.Entities;

public class Wallet
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [Column(TypeName = "decimal(18,2)")]
    public decimal Balance { get; set; } = 0;

    [Required]
    [MaxLength(3)]
    public string Currency { get; set; } = "VND";

    [MaxLength(7)]
    public string Color { get; set; } = "#2563EB";

    /// <summary>
    /// WalletType: 1=Cash, 2=Bank, 3=EWallet, 4=Savings
    /// </summary>
    public int WalletType { get; set; } = 1;

    [MaxLength(100)]
    public string? BankName { get; set; }

    /// <summary>
    /// For savings/goal wallets - target amount
    /// </summary>
    [Column(TypeName = "decimal(18,2)")]
    public decimal? GoalAmount { get; set; }

    /// <summary>
    /// Target date for savings goal
    /// </summary>
    public DateTime? EndDate { get; set; }

    public bool IsDefault { get; set; } = false;
    public bool IsActive { get; set; } = true;
    public bool ExcludeFromTotal { get; set; } = false;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation - balance calculated from BookTransactions
    public ICollection<BookTransaction> Transactions { get; set; } = new List<BookTransaction>();
    public ICollection<Goal> Goals { get; set; } = new List<Goal>();
    public ICollection<RecurringRule> RecurringRules { get; set; } = new List<RecurringRule>();
}