using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class RefreshTokenConfiguration : EntityConfigurationBase<RefreshToken>
{
    public override void ConfigureEntity(EntityTypeBuilder<RefreshToken> builder)
    {
        builder.ToTable("RefreshTokens");

        builder.Property(e => e.Token).IsRequired().HasMaxLength(500);
        builder.Property(e => e.DeviceInfo).HasMaxLength(50);
        builder.Property(e => e.IpAddress).HasMaxLength(50);

        builder.HasOne(e => e.Customer)
            .WithMany(e => e.RefreshTokens)
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(e => e.Token).IsUnique();
    }
}