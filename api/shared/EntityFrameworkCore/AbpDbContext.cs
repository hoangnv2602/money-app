using Microsoft.EntityFrameworkCore;
using Api.Shared.Domain.Entities;

namespace Api.Shared.EntityFrameworkCore;

/// <summary>
/// Base DbContext for all applications
/// </summary>
public abstract class AbpDbContext : DbContext
{
    protected AbpDbContext(DbContextOptions options) : base(options)
    {
    }

    public override int SaveChanges()
    {
        ApplyConcepts();
        return base.SaveChanges();
    }

    public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        ApplyConcepts();
        return base.SaveChangesAsync(cancellationToken);
    }

    private void ApplyConcepts()
    {
        var entries = ChangeTracker.Entries<BaseEntity>();
        foreach (var entry in entries)
        {
            if (entry.State == EntityState.Added)
            {
                entry.Entity.CreationTime = DateTime.UtcNow;
            }
            else if (entry.State == EntityState.Modified)
            {
                entry.Entity.LastModificationTime = DateTime.UtcNow;
            }
        }

        // Handle soft delete
        var deletableEntries = ChangeTracker.Entries<ISoftDelete>();
        foreach (var entry in deletableEntries)
        {
            if (entry.State == EntityState.Deleted)
            {
                entry.State = EntityState.Modified;
                entry.Entity.IsDeleted = true;
                entry.Entity.DeletionTime = DateTime.UtcNow;
            }
        }
    }
}
