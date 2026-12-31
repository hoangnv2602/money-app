using DDD.Customers;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Subscriptions;

public class SubscriptionConfiguration : IEntityTypeConfiguration<Subscription>
{
    public void Configure(EntityTypeBuilder<Subscription> builder)
    {
        // Ba cột này là trạng thái có tập giá trị đóng nhưng lưu dạng chuỗi; ràng buộc ở
        // DB để không lọt giá trị viết sai chính tả từ bất kỳ đường ghi nào.
        builder.ToTable("Subscriptions", t =>
        {
            t.HasCheckConstraint("CK_Subscriptions_Status",
                "\"Status\" IN ('Active', 'Expired', 'Cancelled')");
            t.HasCheckConstraint("CK_Subscriptions_PaymentMethod",
                "\"PaymentMethod\" IN ('BankTransfer', 'AppStore', 'GooglePlay', 'Manual')");
        });

        builder.Property(e => e.Amount).HasColumnType("decimal(18,2)");
        builder.Property(e => e.PaymentMethod).HasMaxLength(50);
        builder.Property(e => e.PaymentId).HasMaxLength(100);
        builder.Property(e => e.Status).HasMaxLength(50);

        builder.HasOne(e => e.Customer)
            .WithMany(e => e.Subscriptions)
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(e => new { e.CustomerId, e.Status });

        builder.HasOne(e => e.SubscriptionPlan)
            .WithMany(e => e.Subscriptions)
            .HasForeignKey(e => e.SubscriptionPlanId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
