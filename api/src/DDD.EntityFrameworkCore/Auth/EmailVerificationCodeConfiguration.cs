using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.Auth;

public class EmailVerificationCodeConfiguration : IEntityTypeConfiguration<EmailVerificationCode>
{
    public void Configure(EntityTypeBuilder<EmailVerificationCode> builder)
    {
        builder.ToTable("EmailVerificationCodes");

        builder.HasKey(e => e.CustomerId);
        builder.Property(e => e.CustomerId).ValueGeneratedNever();
        builder.Property(e => e.CodeHash).IsRequired().HasMaxLength(255);

        builder.HasOne(e => e.Customer)
            .WithOne()
            .HasForeignKey<EmailVerificationCode>(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
