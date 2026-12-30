using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Auth;

public class PasswordResetTokenConfiguration : IEntityTypeConfiguration<PasswordResetToken>
{
    public void Configure(EntityTypeBuilder<PasswordResetToken> builder)
    {
        builder.ToTable("PasswordResetTokens");

        builder.Property(e => e.Email).IsRequired().HasMaxLength(255);
        builder.Property(e => e.TokenHash).IsRequired().HasMaxLength(128);

        builder.Property(e => e.UserType).HasConversion<int>();

        builder.HasIndex(e => e.TokenHash).IsUnique();
        builder.HasIndex(e => new { e.Email, e.UserType });
    }
}
