using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// RefreshToken entity for Admin and Customer authentication
/// </summary>
public class RefreshToken : DeletionAuditedEntity
{
    public int? AdminId { get; set; }
    public int? CustomerId { get; set; }
    public string Token { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
    public DateTime? RevokedAt { get; set; }
    public string? RevokedByIp { get; set; }
    public string? ReplacedByToken { get; set; }
    
    // Navigation
    public Admin? Admin { get; set; }
    public Customer? Customer { get; set; }
}