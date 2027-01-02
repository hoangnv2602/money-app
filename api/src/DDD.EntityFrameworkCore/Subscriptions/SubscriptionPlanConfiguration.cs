using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Subscriptions;

public class SubscriptionPlanConfiguration : IEntityTypeConfiguration<SubscriptionPlan>
{
    public void Configure(EntityTypeBuilder<SubscriptionPlan> builder)
    {
        builder.ToTable("SubscriptionPlans");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Description).HasMaxLength(500);
        builder.Property(e => e.PlanType).HasMaxLength(50);
        builder.Property(e => e.Category).HasMaxLength(50);
        builder.Property(e => e.Price).HasColumnType("decimal(18,2)");
        builder.HasIndex(e => e.GooglePlayProductId).IsUnique();
        builder.Property(e => e.DiscountedPrice).HasColumnType("decimal(18,2)");
    }
}
