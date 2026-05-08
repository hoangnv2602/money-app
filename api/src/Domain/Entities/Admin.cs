using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Admin entity (renamed from User) - users who can access admin panel
/// </summary>
public class Admin : DeletionAuditedEntity
{
    public string Email { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public bool IsEmailVerified { get; set; }
    public string? PhoneNumber { get; set; }
    public DateTime? DateOfBirth { get; set; }
    public bool IsActive { get; set; } = true;
    public string? EmailVerificationToken { get; set; }
    public DateTime? EmailVerificationTokenExpiry { get; set; }
    public string? PasswordResetToken { get; set; }
    public DateTime? PasswordResetTokenExpiry { get; set; }
    
    // Navigation
    public ICollection<AdminRole> AdminRoles { get; set; } = new List<AdminRole>();
    public ICollection<Wallet> Wallets { get; set; } = new List<Wallet>();
}
