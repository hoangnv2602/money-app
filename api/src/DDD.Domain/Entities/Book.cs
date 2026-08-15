using System.ComponentModel.DataAnnotations;

namespace DDD.Domain.Entities;

public class Book
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Description { get; set; }

    [MaxLength(7)]
    public string Color { get; set; } = "#2563EB";

    [MaxLength(50)]
    public string Icon { get; set; } = "book";

    public bool IsDefault { get; set; } = false;
    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<BookTransaction> Transactions { get; set; } = new List<BookTransaction>();
    public ICollection<Budget> Budgets { get; set; } = new List<Budget>();
}