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

        builder.Property(e => e.TokenHash).IsRequired().HasMaxLength(128);
        builder.Property(e => e.DeviceInfo).HasMaxLength(50);
        builder.Property(e => e.IpAddress).HasMaxLength(50);

        // Xoá tài khoản thì phiên đăng nhập phải đi theo; để Restrict thì không xoá nổi
        // customer nào đã từng đăng nhập.
        builder.HasOne(e => e.Customer)
            .WithMany(e => e.RefreshTokens)
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(e => e.TokenHash).IsUnique();
        builder.HasIndex(e => e.CustomerId);
    }
}
