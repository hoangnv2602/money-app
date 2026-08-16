using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class PermissionConfiguration : EntityConfigurationBase<Permission>
{
    public override void ConfigureEntity(EntityTypeBuilder<Permission> builder)
    {
        builder.ToTable("Permissions");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.DisplayName).IsRequired().HasMaxLength(255);
        builder.Property(e => e.Module).IsRequired().HasMaxLength(50);

        builder.HasIndex(e => e.Name).IsUnique();
    }
}