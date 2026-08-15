using System.ComponentModel.DataAnnotations;

namespace DDD.Domain.Entities;

public class Reminder
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    [Required]
    [MaxLength(100)]
    public string Title { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Message { get; set; }

    /// <summary>
    /// ReminderType: 1=Budget, 2=Bill, 3=Goal, 4=Recurring, 5=Custom
    /// </summary>
    public int ReminderType { get; set; }

    public Guid? RelatedId { get; set; } // BudgetId, GoalId, RecurringRuleId, etc.

    public DateTime RemindAt { get; set; }

    public bool IsSent { get; set; } = false;

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}