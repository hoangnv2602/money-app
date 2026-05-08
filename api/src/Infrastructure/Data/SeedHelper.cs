using Microsoft.EntityFrameworkCore;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;
using Api.Src.Infrastructure.Services;

namespace Api.Src.Infrastructure.Data;

public static class SeedHelper
{
    public static async Task SeedAsync(AppDbContext context)
    {
        if (await context.Roles.AnyAsync())
            return;

        var now = DateTime.UtcNow;

        // Permissions
        var permissions = new List<Permission>
        {
            // User Management
            new() { Name = "View Users", Code = "users.view", Description = "View user list", Category = "User Management", CreationTime = now },
            new() { Name = "Create Users", Code = "users.create", Description = "Create new users", Category = "User Management", CreationTime = now },
            new() { Name = "Edit Users", Code = "users.edit", Description = "Edit user information", Category = "User Management", CreationTime = now },
            new() { Name = "Delete Users", Code = "users.delete", Description = "Delete users", Category = "User Management", CreationTime = now },
            
            // Admin Management
            new() { Name = "View Admins", Code = "admins.view", Description = "View admin list", Category = "Admin Management", CreationTime = now },
            new() { Name = "Create Admins", Code = "admins.create", Description = "Create new admins", Category = "Admin Management", CreationTime = now },
            new() { Name = "Edit Admins", Code = "admins.edit", Description = "Edit admin information", Category = "Admin Management", CreationTime = now },
            new() { Name = "Delete Admins", Code = "admins.delete", Description = "Delete admins", Category = "Admin Management", CreationTime = now },
            
            // Role Management
            new() { Name = "View Roles", Code = "roles.view", Description = "View role list", Category = "Role Management", CreationTime = now },
            new() { Name = "Create Roles", Code = "roles.create", Description = "Create new roles", Category = "Role Management", CreationTime = now },
            new() { Name = "Edit Roles", Code = "roles.edit", Description = "Edit role information", Category = "Role Management", CreationTime = now },
            new() { Name = "Delete Roles", Code = "roles.delete", Description = "Delete roles", Category = "Role Management", CreationTime = now },
            
            // Wallet Management
            new() { Name = "View Wallets", Code = "wallets.view", Description = "View wallet list", Category = "Wallet Management", CreationTime = now },
            new() { Name = "Create Wallets", Code = "wallets.create", Description = "Create new wallets", Category = "Wallet Management", CreationTime = now },
            new() { Name = "Edit Wallets", Code = "wallets.edit", Description = "Edit wallet information", Category = "Wallet Management", CreationTime = now },
            new() { Name = "Delete Wallets", Code = "wallets.delete", Description = "Delete wallets", Category = "Wallet Management", CreationTime = now },
            
            // Transaction Management
            new() { Name = "View Transactions", Code = "transactions.view", Description = "View transaction history", Category = "Transaction Management", CreationTime = now },
            new() { Name = "Create Transactions", Code = "transactions.create", Description = "Create new transactions", Category = "Transaction Management", CreationTime = now },
            new() { Name = "Edit Transactions", Code = "transactions.edit", Description = "Edit transactions", Category = "Transaction Management", CreationTime = now },
            new() { Name = "Delete Transactions", Code = "transactions.delete", Description = "Delete transactions", Category = "Transaction Management", CreationTime = now },
            
            // Category Management
            new() { Name = "View Categories", Code = "categories.view", Description = "View category list", Category = "Category Management", CreationTime = now },
            new() { Name = "Create Categories", Code = "categories.create", Description = "Create new categories", Category = "Category Management", CreationTime = now },
            new() { Name = "Edit Categories", Code = "categories.edit", Description = "Edit categories", Category = "Category Management", CreationTime = now },
            new() { Name = "Delete Categories", Code = "categories.delete", Description = "Delete categories", Category = "Category Management", CreationTime = now },
            
            // Settings
            new() { Name = "View Settings", Code = "settings.view", Description = "View system settings", Category = "Settings", CreationTime = now },
            new() { Name = "Edit Settings", Code = "settings.edit", Description = "Edit system settings", Category = "Settings", CreationTime = now },
            
            // Budget Templates
            new() { Name = "View Budget Templates", Code = "budgets.view", Description = "View budget template list", Category = "Budget Management", CreationTime = now },
            new() { Name = "Create Budget Templates", Code = "budgets.create", Description = "Create new budget templates", Category = "Budget Management", CreationTime = now },
            new() { Name = "Edit Budget Templates", Code = "budgets.edit", Description = "Edit budget templates", Category = "Budget Management", CreationTime = now },
            new() { Name = "Delete Budget Templates", Code = "budgets.delete", Description = "Delete budget templates", Category = "Budget Management", CreationTime = now },
            
            // Books
            new() { Name = "View Books", Code = "books.view", Description = "View book list", Category = "Book Management", CreationTime = now },
            new() { Name = "Create Books", Code = "books.create", Description = "Create new books", Category = "Book Management", CreationTime = now },
            new() { Name = "Edit Books", Code = "books.edit", Description = "Edit books", Category = "Book Management", CreationTime = now },
            new() { Name = "Delete Books", Code = "books.delete", Description = "Delete books", Category = "Book Management", CreationTime = now },
            
            // Book Transactions
            new() { Name = "View Book Transactions", Code = "book_transactions.view", Description = "View book transaction list", Category = "Book Transaction Management", CreationTime = now },
            new() { Name = "Create Book Transactions", Code = "book_transactions.create", Description = "Create new book transactions", Category = "Book Transaction Management", CreationTime = now },
            new() { Name = "Edit Book Transactions", Code = "book_transactions.edit", Description = "Edit book transactions", Category = "Book Transaction Management", CreationTime = now },
            new() { Name = "Delete Book Transactions", Code = "book_transactions.delete", Description = "Delete book transactions", Category = "Book Transaction Management", CreationTime = now },
            
            // Subscriptions
            new() { Name = "View Subscriptions", Code = "subscriptions.view", Description = "View subscription list", Category = "Subscription Management", CreationTime = now },
            new() { Name = "Create Subscriptions", Code = "subscriptions.create", Description = "Create new subscriptions", Category = "Subscription Management", CreationTime = now },
            new() { Name = "Edit Subscriptions", Code = "subscriptions.edit", Description = "Edit subscriptions", Category = "Subscription Management", CreationTime = now },
            new() { Name = "Delete Subscriptions", Code = "subscriptions.delete", Description = "Delete subscriptions", Category = "Subscription Management", CreationTime = now },
        };

        await context.Permissions.AddRangeAsync(permissions);
        await context.SaveChangesAsync();

        // Roles
        var superAdmin = new Role { Name = "Super Admin", Code = "super_admin", Description = "Full access to all features", IsDefault = true, IsActive = true, CreationTime = now };
        var admin = new Role { Name = "Admin", Code = "admin", Description = "Admin access without role management", IsDefault = false, IsActive = true, CreationTime = now };
        var manager = new Role { Name = "Manager", Code = "manager", Description = "Can manage users and view all data", IsDefault = false, IsActive = true, CreationTime = now };
        var viewer = new Role { Name = "Viewer", Code = "viewer", Description = "Read-only access", IsDefault = false, IsActive = true, CreationTime = now };

        await context.Roles.AddRangeAsync(superAdmin, admin, manager, viewer);
        await context.SaveChangesAsync();

        // Role Permissions
        var allPerms = permissions.Select(p => new RolePermission { RoleId = superAdmin.Id, PermissionId = p.Id, CreationTime = now }).ToList();
        var adminPerms = permissions.Where(p => p.Code != "roles.create" && p.Code != "roles.delete")
            .Select(p => new RolePermission { RoleId = admin.Id, PermissionId = p.Id, CreationTime = now }).ToList();
        var managerPerms = permissions.Where(p => p.Code.StartsWith("users.") || p.Code.StartsWith("wallets.view") || p.Code.StartsWith("transactions.view") || p.Code == "settings.view")
            .Select(p => new RolePermission { RoleId = manager.Id, PermissionId = p.Id, CreationTime = now }).ToList();
        var viewerPerms = permissions.Where(p => p.Code.EndsWith(".view"))
            .Select(p => new RolePermission { RoleId = viewer.Id, PermissionId = p.Id, CreationTime = now }).ToList();

        await context.RolePermissions.AddRangeAsync(allPerms.Concat(adminPerms).Concat(managerPerms).Concat(viewerPerms));
        await context.SaveChangesAsync();

        // Admin
        var hasher = new PasswordHasher();
        var defaultAdmin = new Admin
        {
            Email = "admin@supperapp.com",
            PasswordHash = hasher.HashPassword("Admin123!"),
            FullName = "Super Admin",
            IsEmailVerified = true,
            IsActive = true,
            CreationTime = now
        };

        await context.Admins.AddAsync(defaultAdmin);
        await context.SaveChangesAsync();

        await context.AdminRoles.AddAsync(new AdminRole { AdminId = defaultAdmin.Id, RoleId = superAdmin.Id, CreationTime = now });
        await context.SaveChangesAsync();

        // Category Groups
        var incomeGroup = new CategoryGroup { Name = "Thu Nhập", Code = "income", Type = "INCOME", Description = "Các khoản tiền vào", IconName = "TrendingUp", Color = "#22C55E", DisplayOrder = 1, IsSystem = true, CreationTime = now };
        var expenseGroup = new CategoryGroup { Name = "Chi Tiêu", Code = "expense", Type = "EXPENSE", Description = "Các khoản tiền ra", IconName = "TrendingDown", Color = "#EF4444", DisplayOrder = 2, IsSystem = true, CreationTime = now };
        var debtGroup = new CategoryGroup { Name = "Vay / Nợ", Code = "debt", Type = "DEBT", Description = "Quản lý vay và nợ", IconName = "CreditCard", Color = "#F59E0B", DisplayOrder = 3, IsSystem = true, CreationTime = now };

        await context.CategoryGroups.AddRangeAsync(incomeGroup, expenseGroup, debtGroup);
        await context.SaveChangesAsync();

        // Categories
        var categories = new List<Category>
        {
            new() { CategoryGroupId = incomeGroup.Id, Name = "Lương", Description = "Tiền lương hàng tháng", IconName = "Briefcase", Color = "#22C55E", DisplayOrder = 1, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = incomeGroup.Id, Name = "Thưởng", Description = "Tiền thưởng, bonus", IconName = "Gift", Color = "#22C55E", DisplayOrder = 2, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = incomeGroup.Id, Name = "Đầu Tư", Description = "Lợi nhuận từ đầu tư", IconName = "LineChart", Color = "#22C55E", DisplayOrder = 3, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = incomeGroup.Id, Name = "Kinh Doanh", Description = "Thu nhập từ kinh doanh", IconName = "Store", Color = "#22C55E", DisplayOrder = 4, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = incomeGroup.Id, Name = "Khác", Description = "Thu nhập khác", IconName = "Plus", Color = "#22C55E", DisplayOrder = 5, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = expenseGroup.Id, Name = "Ăn Uống", Description = "Chi phí ăn uống", IconName = "Utensils", Color = "#EF4444", DisplayOrder = 1, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = expenseGroup.Id, Name = "Di Chuyển", Description = "Chi phí đi lại", IconName = "Car", Color = "#EF4444", DisplayOrder = 2, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = expenseGroup.Id, Name = "Mua Sắm", Description = "Chi phí mua sắm", IconName = "ShoppingBag", Color = "#EF4444", DisplayOrder = 3, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = expenseGroup.Id, Name = "Nhà Cửa", Description = "Chi phí nhà ở, điện nước", IconName = "Home", Color = "#EF4444", DisplayOrder = 4, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = expenseGroup.Id, Name = "Giải Trí", Description = "Chi phí giải trí", IconName = "Gamepad2", Color = "#EF4444", DisplayOrder = 5, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = expenseGroup.Id, Name = "Sức Khỏe", Description = "Chi phí y tế, bảo hiểm", IconName = "Heart", Color = "#EF4444", DisplayOrder = 6, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = expenseGroup.Id, Name = "Giáo Dục", Description = "Chi phí học tập", IconName = "GraduationCap", Color = "#EF4444", DisplayOrder = 7, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = expenseGroup.Id, Name = "Khác", Description = "Chi phí khác", IconName = "MoreHorizontal", Color = "#EF4444", DisplayOrder = 8, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = debtGroup.Id, Name = "Vay", Description = "Tiền bạn vay người khác", IconName = "ArrowUpCircle", Color = "#F59E0B", DisplayOrder = 1, IsDebit = true, IsDefault = true, CreationTime = now },
            new() { CategoryGroupId = debtGroup.Id, Name = "Nợ", Description = "Tiền người khác nợ bạn", IconName = "ArrowDownCircle", Color = "#F59E0B", DisplayOrder = 2, IsDebit = false, IsDefault = true, CreationTime = now },
        };

        await context.Categories.AddRangeAsync(categories);
        await context.SaveChangesAsync();
    }
}