using Microsoft.EntityFrameworkCore;
using Shared.EntityFrameworkCore.Base;
using DDD.Domain.Entities;

namespace DDD.EntityFrameworkCore;

public class AppDbContext : AbpDbContext
{
    public DbSet<Admin> Admins { get; set; } = null!;
    public DbSet<Customer> Customers { get; set; } = null!;
    public DbSet<Transaction> Transactions { get; set; } = null!;
    public DbSet<Role> Roles { get; set; } = null!;
    public DbSet<Permission> Permissions { get; set; } = null!;
    public DbSet<CategoryGroup> CategoryGroups { get; set; } = null!;
    public DbSet<Category> Categories { get; set; } = null!;
    public DbSet<Wallet> Wallets { get; set; } = null!;
    public DbSet<Budget> Budgets { get; set; } = null!;
    public DbSet<RecurringRule> RecurringRules { get; set; } = null!;
    public DbSet<Goal> Goals { get; set; } = null!;
    public DbSet<Reminder> Reminders { get; set; } = null!;
    public DbSet<SubscriptionPlan> SubscriptionPlans { get; set; } = null!;
    public DbSet<Subscription> Subscriptions { get; set; } = null!;
    public DbSet<RefreshToken> RefreshTokens { get; set; } = null!;
    public DbSet<PasswordResetToken> PasswordResetTokens { get; set; } = null!;

    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }

    /// <summary>
    /// Đóng dấu <see cref="ISyncable.UpdatedAt"/> cho mọi bản ghi vừa thêm hoặc vừa sửa.
    ///
    /// Làm tập trung ở đây chứ không rải trong từng service: client đồng bộ delta bằng
    /// cách hỏi "có gì đổi sau mốc này", nên chỉ cần một đường ghi quên đóng dấu là bản
    /// ghi đó không bao giờ xuống tới máy người dùng — và lỗi kiểu ấy im lặng tuyệt đối.
    /// </summary>
    public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        StampSyncTimestamps();
        return base.SaveChangesAsync(cancellationToken);
    }

    public override int SaveChanges()
    {
        StampSyncTimestamps();
        return base.SaveChanges();
    }

    private void StampSyncTimestamps()
    {
        var now = DateTime.UtcNow;

        foreach (var entry in ChangeTracker.Entries<ISyncable>())
        {
            if (entry.State is EntityState.Added or EntityState.Modified)
                entry.Entity.UpdatedAt = now;
        }
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.ApplyConfigurationsFromAssembly(typeof(AppDbContext).Assembly);

        // Bản ghi đã xoá mềm biến mất khỏi mọi truy vấn, kể cả khi nạp qua navigation.
        // Cần đọc cả bản ghi đã xoá (khôi phục, đối soát) thì dùng IgnoreQueryFilters().
        modelBuilder.Entity<Wallet>().HasQueryFilter(w => w.DeletedAt == null);
        modelBuilder.Entity<Transaction>().HasQueryFilter(t => t.DeletedAt == null);
        modelBuilder.Entity<Budget>().HasQueryFilter(b => b.DeletedAt == null);
        modelBuilder.Entity<Category>().HasQueryFilter(c => c.DeletedAt == null);

        // RecurringRule bắt buộc thuộc một ví, nên phải lọc cùng nhịp với ví: ví đã xoá thì
        // quy tắc của nó cũng phải biến mất, nếu không job nền vẫn sinh giao dịch cho ví đã xoá.
        modelBuilder.Entity<RecurringRule>().HasQueryFilter(r => r.Wallet!.DeletedAt == null);
    }
}