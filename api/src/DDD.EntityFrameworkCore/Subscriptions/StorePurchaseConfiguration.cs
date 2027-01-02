using DDD.Customers;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.Subscriptions;

public class StorePurchaseConfiguration : IEntityTypeConfiguration<StorePurchase>
{
    public void Configure(EntityTypeBuilder<StorePurchase> builder)
    {
        builder.ToTable("StorePurchases");

        builder.Property(e => e.Store).IsRequired().HasMaxLength(50);
        builder.Property(e => e.ProductId).IsRequired().HasMaxLength(100);
        builder.Property(e => e.PurchaseToken).IsRequired().HasMaxLength(1000);
        builder.Property(e => e.State).IsRequired().HasMaxLength(60);

        // Một lần mua chỉ mở gói cho một tài khoản, kể cả khi hai máy gửi lên cùng lúc.
        builder.HasIndex(e => e.PurchaseToken).IsUnique();
        builder.HasIndex(e => e.NextCheckAt);
        builder.HasIndex(e => e.CustomerId);

        builder.HasOne(e => e.Customer).WithMany().HasForeignKey(e => e.CustomerId).OnDelete(DeleteBehavior.Cascade);
        builder.HasOne(e => e.Subscription).WithMany().HasForeignKey(e => e.SubscriptionId).OnDelete(DeleteBehavior.SetNull);
    }
}
