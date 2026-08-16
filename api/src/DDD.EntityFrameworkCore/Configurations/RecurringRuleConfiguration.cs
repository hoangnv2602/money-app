using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class RecurringRuleConfiguration : EntityConfigurationBase<RecurringRule>
{
    public override void ConfigureEntity(EntityTypeBuilder<RecurringRule> builder)
    {
        builder.ToTable("RecurringRules", t =>
        {
            t.HasCheckConstraint("CK_RecurringRules_Amount_Positive", "\"Amount\" > 0");
            t.HasCheckConstraint("CK_RecurringRules_DayOfMonth_Range",
                "\"DayOfMonth\" IS NULL OR \"DayOfMonth\" BETWEEN 1 AND 31");
        });

        builder.Property(e => e.Description).IsRequired().HasMaxLength(255);
        builder.Property(e => e.Amount).HasColumnType("decimal(18,2)");
        builder.Property(e => e.TransactionType).HasConversion<int>();
        builder.Property(e => e.Frequency).HasConversion<int>();

        builder.HasOne(e => e.Customer)
            .WithMany()
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(e => e.Category)
            .WithMany()
            .HasForeignKey(e => e.CategoryId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(e => e.Wallet)
            .WithMany(w => w.RecurringRules)
            .HasForeignKey(e => e.WalletId)
            .OnDelete(DeleteBehavior.Cascade);

        // Job nền quét đúng theo hai cột này.
        builder.HasIndex(e => new { e.IsActive, e.NextRunDate });
    }
}
