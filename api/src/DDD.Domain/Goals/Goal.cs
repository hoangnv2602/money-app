using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using DDD.Customers;
using DDD.Wallets;

namespace DDD.Goals;

public class Goal
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    /// <summary>Null nếu mục tiêu không gắn với ví cụ thể, hoặc ví đã bị xoá.</summary>
    public Guid? WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Description { get; set; }

    [Column(TypeName = "decimal(18,2)")]
    public decimal TargetAmount { get; set; }

    public DateTime? TargetDate { get; set; }

    public GoalStatus Status { get; set; } = GoalStatus.InProgress;

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}
