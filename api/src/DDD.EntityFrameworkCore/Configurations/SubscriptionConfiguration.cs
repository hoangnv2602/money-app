using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class SubscriptionConfiguration : EntityConfigurationBase<Subscription>
{
    public override void ConfigureEntity(EntityTypeBuilder<Subscription> builder)
    {
        builder.ToTable("Subscriptions");

        builder.Property(e => e.Amount).HasColumnType("decimal(18,2)");
        builder.Property(e => e.PaymentMethod).HasMaxLength(50);
        builder.Property(e => e.PaymentId).HasMaxLength(100);
        builder.Property(e => e.Status).HasMaxLength(50);

        builder.HasOne(e => e.Customer)
            .WithMany(e => e.Subscriptions)
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(e => e.SubscriptionPlan)
            .WithMany(e => e.Subscriptions)
            .HasForeignKey(e => e.SubscriptionPlanId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}