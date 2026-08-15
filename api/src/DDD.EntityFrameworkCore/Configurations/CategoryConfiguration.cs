using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class CategoryConfiguration : EntityConfigurationBase<Category>
{
    public override void ConfigureEntity(EntityTypeBuilder<Category> builder)
    {
        builder.ToTable("Categories");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Color).HasMaxLength(7);
        builder.Property(e => e.Icon).HasMaxLength(50);

        builder.HasOne(e => e.CategoryGroup)
            .WithMany(e => e.Categories)
            .HasForeignKey(e => e.CategoryGroupId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}