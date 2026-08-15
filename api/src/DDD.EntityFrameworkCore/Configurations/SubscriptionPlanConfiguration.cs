using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class SubscriptionPlanConfiguration : EntityConfigurationBase<SubscriptionPlan>
{
    public override void ConfigureEntity(EntityTypeBuilder<SubscriptionPlan> builder)
    {
        builder.ToTable("SubscriptionPlans");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Description).HasMaxLength(500);
        builder.Property(e => e.PlanType).HasMaxLength(50);
        builder.Property(e => e.Price).HasColumnType("decimal(18,2)");
        builder.Property(e => e.DiscountedPrice).HasColumnType("decimal(18,2)");
    }
}