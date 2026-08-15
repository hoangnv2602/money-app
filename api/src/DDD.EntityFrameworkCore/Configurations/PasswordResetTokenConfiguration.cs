using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class PasswordResetTokenConfiguration : EntityConfigurationBase<PasswordResetToken>
{
    public override void ConfigureEntity(EntityTypeBuilder<PasswordResetToken> builder)
    {
        builder.ToTable("PasswordResetTokens");

        builder.Property(e => e.Email).IsRequired().HasMaxLength(255);
        builder.Property(e => e.TokenHash).IsRequired().HasMaxLength(128);

        builder.HasIndex(e => e.TokenHash).IsUnique();
        builder.HasIndex(e => e.Email);
    }
}
