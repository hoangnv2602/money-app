using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class CategoryGroupConfiguration : IEntityTypeConfiguration<CategoryGroup>
{
    public void Configure(EntityTypeBuilder<CategoryGroup> builder)
    {
        builder.ToTable("CategoryGroups");

        builder.HasKey(cg => cg.Id);
        
        builder.Property(cg => cg.Name)
            .IsRequired()
            .HasMaxLength(100);
            
        builder.Property(cg => cg.Code)
            .IsRequired()
            .HasMaxLength(50);
            
        builder.Property(cg => cg.Type)
            .IsRequired()
            .HasMaxLength(20); // INCOME, EXPENSE, DEBT
            
        builder.Property(cg => cg.Description)
            .HasMaxLength(500);
            
        builder.Property(cg => cg.IconName)
            .HasMaxLength(50);
            
        builder.Property(cg => cg.Color)
            .HasMaxLength(7);
        
        builder.Property(cg => cg.IsDebit)
            .IsRequired(false);

        builder.HasIndex(cg => cg.Code)
            .IsUnique();
            
        builder.HasIndex(cg => cg.Type);
    }
}