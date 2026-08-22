using DDD.Customers;
using DDD.Wallets;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Goals;

public class GoalConfiguration : IEntityTypeConfiguration<Goal>
{
    public void Configure(EntityTypeBuilder<Goal> builder)
    {
        builder.ToTable("Goals");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Description).HasMaxLength(500);
        builder.Property(e => e.TargetAmount).HasColumnType("decimal(18,2)");

        builder.Property(e => e.Status).HasConversion<int>();

        // Xoá tài khoản thì dữ liệu riêng đi theo; để Restrict thì không xoá nổi khách hàng nào.
        builder.HasOne(e => e.Customer)
            .WithMany()
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(e => e.Wallet)
            .WithMany(w => w.Goals)
            .HasForeignKey(e => e.WalletId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasIndex(e => e.CustomerId);
    }
}
