using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.Auth;

public class EmailVerificationCodeConfiguration : IEntityTypeConfiguration<EmailVerificationCode>
{
    public void Configure(EntityTypeBuilder<EmailVerificationCode> builder)
    {
        builder.ToTable("EmailVerificationCodes");

        builder.HasKey(e => e.Email);
        builder.Property(e => e.Email).HasMaxLength(255);
        builder.Property(e => e.CodeHash).IsRequired().HasMaxLength(255);
    }
}
