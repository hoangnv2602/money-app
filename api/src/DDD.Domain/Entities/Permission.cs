using System.ComponentModel.DataAnnotations;

namespace DDD.Domain.Entities;

public class Permission
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(255)]
    public string? Description { get; set; }

    [Required]
    [MaxLength(50)]
    public string Module { get; set; } = string.Empty; // e.g., "Customer", "Category", "Role"

    public bool CanView { get; set; } = true;
    public bool CanCreate { get; set; } = true;
    public bool CanUpdate { get; set; } = true;
    public bool CanDelete { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    public ICollection<Role> Roles { get; set; } = new List<Role>();
}