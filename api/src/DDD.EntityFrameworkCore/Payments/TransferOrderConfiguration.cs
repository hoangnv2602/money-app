using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.Payments;

public class TransferOrderConfiguration : IEntityTypeConfiguration<TransferOrder>
{
    public void Configure(EntityTypeBuilder<TransferOrder> builder)
    {
        builder.ToTable("TransferOrders");

        builder.Property(e => e.Code).IsRequired().HasMaxLength(20);
        builder.Property(e => e.Amount).HasColumnType("decimal(18,2)");

        // Trùng mã là không biết tiền của ai.
        builder.HasIndex(e => e.Code).IsUnique();
        builder.HasIndex(e => new { e.CustomerId, e.CreatedAt });
        builder.HasIndex(e => new { e.Status, e.CreatedAt });

        builder.HasOne(e => e.Customer).WithMany().HasForeignKey(e => e.CustomerId).OnDelete(DeleteBehavior.Cascade);
        builder.HasOne(e => e.SubscriptionPlan).WithMany().HasForeignKey(e => e.SubscriptionPlanId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
