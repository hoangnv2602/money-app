using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Shared.Domain.Entities;

namespace Api.Shared.EntityFrameworkCore.Configurations;

/// <summary>
/// Base configuration for entities
/// </summary>
public abstract class EntityConfiguration<TEntity> : IEntityTypeConfiguration<TEntity> 
    where TEntity : class
{
    public virtual void Configure(EntityTypeBuilder<TEntity> builder)
    {
        builder.HasKey("Id");
    }
}

/// <summary>
/// Base configuration for base entities with Id, CreationTime
/// </summary>
public abstract class BaseEntityConfiguration<TEntity> : IEntityTypeConfiguration<TEntity> 
    where TEntity : BaseEntity
{
    public virtual void Configure(EntityTypeBuilder<TEntity> builder)
    {
        builder.HasKey(e => e.Id);
        
        builder.Property(e => e.CreationTime)
            .IsRequired();
    }
}

/// <summary>
/// Base configuration for soft delete entities
/// </summary>
public abstract class DeletionAuditedEntityConfiguration<TEntity> : BaseEntityConfiguration<TEntity> 
    where TEntity : DeletionAuditedEntity
{
    public override void Configure(EntityTypeBuilder<TEntity> builder)
    {
        base.Configure(builder);
        
        builder.Property(e => e.IsDeleted)
            .IsRequired()
            .HasDefaultValue(false);
            
        builder.HasQueryFilter(e => !e.IsDeleted);
    }
}
