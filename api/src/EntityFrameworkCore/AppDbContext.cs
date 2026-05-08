using Microsoft.EntityFrameworkCore;
using Api.Shared.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore;

/// <summary>
/// Main application DbContext
/// </summary>
public class AppDbContext : AbpDbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }

    // Admin & Auth (internal staff)
    public DbSet<Admin> Admins => Set<Admin>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
    
    // Roles & Permissions
    public DbSet<Permission> Permissions => Set<Permission>();
    public DbSet<Role> Roles => Set<Role>();
    public DbSet<RolePermission> RolePermissions => Set<RolePermission>();
    public DbSet<AdminRole> AdminRoles => Set<AdminRole>();
    
    // Customer (app users - separate from Admin for security)
    public DbSet<Customer> Customers => Set<Customer>();
    
    // Category Management
    public DbSet<CategoryGroup> CategoryGroups => Set<CategoryGroup>();
    public DbSet<Category> Categories => Set<Category>();
    
    // Budget Management
    public DbSet<Budget> Budgets => Set<Budget>();
    public DbSet<BudgetTemplate> BudgetTemplates => Set<BudgetTemplate>();
    
    // Books & Transactions (Money App)
    public DbSet<Book> Books => Set<Book>();
    public DbSet<BookTransaction> BookTransactions => Set<BookTransaction>();
    public DbSet<Subscription> Subscriptions => Set<Subscription>();
    
    // Device Tokens (FCM)
    public DbSet<DeviceToken> DeviceTokens => Set<DeviceToken>();
    
    // Wallet & Transaction (Customer's wallet)
    public DbSet<Wallet> Wallets => Set<Wallet>();
    public DbSet<Transaction> Transactions => Set<Transaction>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        
        // Apply all entity configurations from current assembly
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(AppDbContext).Assembly);
    }
}