using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using System.ComponentModel.DataAnnotations;

namespace Shared.EntityFrameworkCore.Base;

public abstract class AbpDbContext : DbContext
{
    public AbpDbContext(DbContextOptions options) : base(options)
    {
    }

    public override async Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        ApplyConcepts();
        return await base.SaveChangesAsync(cancellationToken);
    }

    public override async Task<int> SaveChangesAsync(bool acceptAllChangesOnSuccess, CancellationToken cancellationToken = default)
    {
        ApplyConcepts();
        return await base.SaveChangesAsync(acceptAllChangesOnSuccess, cancellationToken);
    }

    private void ApplyConcepts()
    {
        var entries = ChangeTracker.Entries()
            .Where(e => e.State == EntityState.Added || e.State == EntityState.Modified);

        foreach (var entry in entries)
        {
            if (entry.Entity is IHasCreationTime hasCreationTime && entry.State == EntityState.Added)
            {
                hasCreationTime.CreationTime = DateTime.UtcNow;
            }

            if (entry.Entity is IHasModificationTime hasModificationTime && entry.State == EntityState.Modified)
            {
                hasModificationTime.LastModificationTime = DateTime.UtcNow;
            }

            if (entry.Entity is ISoftDelete softDelete && entry.State == EntityState.Deleted)
            {
                entry.State = EntityState.Modified;
                softDelete.IsDeleted = true;
            }
        }
    }

    public override int SaveChanges()
    {
        ApplyConcepts();
        return base.SaveChanges();
    }

    public override int SaveChanges(bool acceptAllChangesOnSuccess)
    {
        ApplyConcepts();
        return base.SaveChanges(acceptAllChangesOnSuccess);
    }
}

public interface IHasCreationTime
{
    DateTime CreationTime { get; set; }
}

public interface IHasModificationTime
{
    DateTime? LastModificationTime { get; set; }
}

public interface ISoftDelete
{
    bool IsDeleted { get; set; }
}