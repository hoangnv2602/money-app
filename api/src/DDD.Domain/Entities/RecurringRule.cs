using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace DDD.Domain.Entities;

public class RecurringRule
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    public Guid CategoryId { get; set; }
    public Category? Category { get; set; }

    public Guid? WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    [Required]
    [MaxLength(255)]
    public string Description { get; set; } = string.Empty;

    [Column(TypeName = "decimal(18,2)")]
    public decimal Amount { get; set; }

    public int TransactionType { get; set; } // 1=Income, 2=Expense

    /// <summary>
    /// Frequency in days: 1=Daily, 7=Weekly, 14=BiWeekly, 30=Monthly, 90=Quarterly, 365=Yearly
    /// </summary>
    public int FrequencyDays { get; set; } = 30;

    public DateTime NextRunDate { get; set; }

    public DateTime? EndDate { get; set; }

    public bool IsActive { get; set; } = true;

    public int? DayOfMonth { get; set; } // For monthly: 1-31

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<BookTransaction> GeneratedTransactions { get; set; } = new List<BookTransaction>();
}