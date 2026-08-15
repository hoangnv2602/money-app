using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace DDD.Domain.Entities;

public class BookTransaction
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid BookId { get; set; }
    public Book? Book { get; set; }

    public Guid? WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    public Guid CategoryId { get; set; }
    public Category? Category { get; set; }

    [Required]
    [MaxLength(255)]
    public string Description { get; set; } = string.Empty;

    [Column(TypeName = "decimal(18,2)")]
    public decimal Amount { get; set; }

    /// <summary>
    /// TransactionType: 1=Income, 2=Expense, 3=Debt
    /// </summary>
    public int TransactionType { get; set; }

    public DateTime TransactionDate { get; set; }

    [MaxLength(500)]
    public string? Note { get; set; }

    [MaxLength(7)]
    public string? Color { get; set; }

    /// <summary>
    /// If true, this transaction was generated from a RecurringRule
    /// </summary>
    public bool IsRecurring { get; set; } = false;

    public Guid? RecurringRuleId { get; set; }
    public RecurringRule? RecurringRule { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}