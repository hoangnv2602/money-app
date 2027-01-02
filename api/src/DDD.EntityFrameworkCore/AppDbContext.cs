using DDD.AdminUsers;
using DDD.Assistant;
using DDD.Auth;
using DDD.BankLinks;
using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.Currencies;
using DDD.Customers;
using DDD.Devices;
using DDD.Notifications;
using DDD.Payments;
using DDD.Permissions;
using DDD.RecurringRules;
using DDD.Events;
using DDD.Reminders;
using DDD.Roles;
using DDD.Subscriptions;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using Microsoft.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore;

public class AppDbContext : DbContext
{
    public DbSet<Admin> Admins { get; set; } = null!;
    public DbSet<Customer> Customers { get; set; } = null!;
    public DbSet<Transaction> Transactions { get; set; } = null!;
    public DbSet<Role> Roles { get; set; } = null!;
    public DbSet<Permission> Permissions { get; set; } = null!;
    public DbSet<CategoryGroup> CategoryGroups { get; set; } = null!;
    public DbSet<Category> Categories { get; set; } = null!;
    public DbSet<Currency> Currencies { get; set; } = null!;
    public DbSet<Wallet> Wallets { get; set; } = null!;
    public DbSet<WalletShare> WalletShares { get; set; } = null!;
    public DbSet<Budget> Budgets { get; set; } = null!;
    public DbSet<RecurringRule> RecurringRules { get; set; } = null!;
    public DbSet<Event> Events { get; set; } = null!;
    public DbSet<AppNotification> Notifications { get; set; } = null!;
    public DbSet<Reminder> Reminders { get; set; } = null!;
    public DbSet<SubscriptionPlan> SubscriptionPlans { get; set; } = null!;
    public DbSet<Subscription> Subscriptions { get; set; } = null!;
    public DbSet<StorePurchase> StorePurchases { get; set; } = null!;
    public DbSet<TransferOrder> TransferOrders { get; set; } = null!;
    public DbSet<BankAccount> BankAccounts { get; set; } = null!;
    public DbSet<RefreshToken> RefreshTokens { get; set; } = null!;
    public DbSet<PasswordResetToken> PasswordResetTokens { get; set; } = null!;
    public DbSet<EmailVerificationCode> EmailVerificationCodes { get; set; } = null!;
    public DbSet<CustomerDevice> CustomerDevices { get; set; } = null!;
    public DbSet<AiUsage> AiUsages { get; set; } = null!;
    public DbSet<BankLink> BankLinks { get; set; } = null!;
    public DbSet<BankTransaction> BankTransactions { get; set; } = null!;

    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }

    /// <summary>
    /// Đóng dấu <see cref="ISyncable.UpdatedAt"/> cho mọi bản ghi vừa thêm hoặc vừa sửa.
    ///
    /// Làm tập trung ở đây chứ không rải trong từng service: client đồng bộ delta bằng
    /// cách hỏi "có gì đổi sau mốc này", nên chỉ cần một đường ghi quên đóng dấu là bản
    /// ghi đó không bao giờ xuống tới máy người dùng — và lỗi kiểu ấy im lặng tuyệt đối.
    ///
    /// Chặn ở hai overload nhận <c>acceptAllChangesOnSuccess</c> vì đó là điểm hợp lưu:
    /// <c>SaveChanges()</c> và <c>SaveChangesAsync(ct)</c> của EF đều gọi xuống đây. Trước đây
    /// chỉ chặn hai overload không tham số nên bất kỳ ai gọi bản có tham số là bỏ qua đóng dấu.
    /// </summary>
    public override int SaveChanges(bool acceptAllChangesOnSuccess)
    {
        StampSyncTimestamps();
        return base.SaveChanges(acceptAllChangesOnSuccess);
    }

    public override Task<int> SaveChangesAsync(
        bool acceptAllChangesOnSuccess,
        CancellationToken cancellationToken = default)
    {
        StampSyncTimestamps();
        return base.SaveChangesAsync(acceptAllChangesOnSuccess, cancellationToken);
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

        // Ví đã xoá thì lời mời và quyền xem chung cũng hết hiệu lực.
        modelBuilder.Entity<WalletShare>().HasQueryFilter(s => s.Wallet!.DeletedAt == null);

        // Khoá của ví đã xoá không được nhận thêm biến động số dư.
        modelBuilder.Entity<BankLink>().HasQueryFilter(l => l.Wallet!.DeletedAt == null);
        modelBuilder.Entity<BankTransaction>().HasQueryFilter(t => t.BankLink!.Wallet!.DeletedAt == null);
    }
}
