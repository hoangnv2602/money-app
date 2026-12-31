using DDD.Customers;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Wallets;

public class WalletConfiguration : IEntityTypeConfiguration<Wallet>
{
    public void Configure(EntityTypeBuilder<Wallet> builder)
    {
        builder.ToTable("Wallets");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Currency).IsRequired().HasMaxLength(3);
        builder.Property(e => e.Color).HasMaxLength(7);
        builder.Property(e => e.InitialBalance).HasColumnType("decimal(18,2)");
        builder.Property(e => e.WalletType).HasConversion<int>();
        builder.Property(e => e.Note).HasMaxLength(500);
        builder.Property(e => e.TargetAmount).HasColumnType("decimal(18,2)");

        builder.Property(e => e.CreditLimit).HasColumnType("decimal(18,2)");
        builder.Property(e => e.HiddenCategoryIds).HasDefaultValueSql("'{}'::uuid[]");

        builder.HasOne(e => e.Customer)
            .WithMany(e => e.Wallets)
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(e => e.CustomerId);
    }
}
