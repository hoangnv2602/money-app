using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class BudgetConfiguration : IEntityTypeConfiguration<Budget>
{
    public void Configure(EntityTypeBuilder<Budget> builder)
    {
        builder.ToTable("Budgets");

        builder.HasKey(b => b.Id);
        
        builder.Property(b => b.PeriodType)
            .IsRequired()
            .HasMaxLength(20); // WEEKLY, MONTHLY, YEARLY
            
        builder.Property(b => b.Amount)
            .HasColumnType("decimal(18,2)");
            
        builder.Property(b => b.Spent)
            .HasColumnType("decimal(18,2)")
            .HasDefaultValue(0);

        builder.HasOne(b => b.Customer)
            .WithMany()
            .HasForeignKey(b => b.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);
            
        builder.HasOne(b => b.Category)
            .WithMany()
            .HasForeignKey(b => b.CategoryId)
            .OnDelete(DeleteBehavior.Cascade);
            
        // Một customer chỉ có 1 budget cho mỗi category mỗi period type
        builder.HasIndex(b => new { b.CustomerId, b.CategoryId, b.PeriodType })
            .IsUnique();
            
        builder.HasIndex(b => b.CustomerId);
        builder.HasIndex(b => b.CategoryId);
    }
}