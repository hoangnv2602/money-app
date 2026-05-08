using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class CategoryConfiguration : IEntityTypeConfiguration<Category>
{
    public void Configure(EntityTypeBuilder<Category> builder)
    {
        builder.ToTable("Categories");

        builder.HasKey(c => c.Id);
        
        builder.Property(c => c.Name)
            .IsRequired()
            .HasMaxLength(100);
            
        builder.Property(c => c.Description)
            .HasMaxLength(500);
            
        builder.Property(c => c.IconName)
            .HasMaxLength(50);
            
        builder.Property(c => c.Color)
            .HasMaxLength(7);

        builder.HasOne(c => c.CategoryGroup)
            .WithMany(cg => cg.Categories)
            .HasForeignKey(c => c.CategoryGroupId)
            .OnDelete(DeleteBehavior.Cascade);
            
        builder.HasIndex(c => c.CategoryGroupId);
        builder.HasIndex(c => new { c.CategoryGroupId, c.Name });
    }
}