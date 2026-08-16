using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class WalletConfiguration : EntityConfigurationBase<Wallet>
{
    public override void ConfigureEntity(EntityTypeBuilder<Wallet> builder)
    {
        builder.ToTable("Wallets");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Currency).IsRequired().HasMaxLength(3);
        builder.Property(e => e.Color).HasMaxLength(7);
        builder.Property(e => e.InitialBalance).HasColumnType("decimal(18,2)");
        builder.Property(e => e.WalletType).HasConversion<int>();

        builder.HasOne(e => e.Customer)
            .WithMany(e => e.Wallets)
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(e => e.CustomerId);
    }
}
