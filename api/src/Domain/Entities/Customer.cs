using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Customer entity - app users who use the mobile wallet app
/// Separate from Admin (internal staff) for security isolation
/// </summary>
public class Customer : DeletionAuditedEntity
{
    public string Email { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public bool IsEmailVerified { get; set; }
    public bool IsPhoneVerified { get; set; }
    public bool IsActive { get; set; } = true;
    public string? EmailVerificationToken { get; set; }
    public DateTime? EmailVerificationTokenExpiry { get; set; }
    public string? PasswordHash { get; set; }
    
    // FCM for push notifications
    public string? FcmToken { get; set; }
    public DateTime? FcmTokenUpdatedAt { get; set; }
    
    // KYC fields
    public DateTime? DateOfBirth { get; set; }
    public string? NationalId { get; set; }
    public bool IsKycVerified { get; set; }
    
    // Navigation
    public ICollection<Wallet> Wallets { get; set; } = new List<Wallet>();
    public ICollection<Transaction> Transactions { get; set; } = new List<Transaction>();
}