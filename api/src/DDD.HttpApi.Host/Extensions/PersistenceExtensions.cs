using DDD.Notifications;
using System.Reflection;
using DDD.AdminUsers;
using DDD.Assistant;
using DDD.Auth;
using DDD.BankLinks;
using DDD.Budgets;
using DDD.Categories;
using DDD.Currencies;
using DDD.Customers;
using DDD.Dashboard;
using DDD.EntityFrameworkCore;
using DDD.Payments;
using DDD.Permissions;
using DDD.RecurringRules;
using DDD.Events;
using DDD.Reminders;
using DDD.Roles;
using DDD.Subscriptions;
using DDD.Sync;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.OpenApi;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using DDD.Devices;

namespace DDD.HttpApi.Host.Extensions;

public static class PersistenceExtensions
{
    public static IServiceCollection AddPersistence(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("DefaultConnection");
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new InvalidOperationException(
                "Connection string 'DefaultConnection' is not configured. Đặt qua biến môi trường " +
                "ConnectionStrings__DefaultConnection, hoặc chạy ở Development để dùng " +
                "appsettings.Development.json.");
        }

        services.AddDbContext<AppDbContext>(options =>
            options.UseNpgsql(connectionString, npgsqlOptions =>
            {
                npgsqlOptions.EnableRetryOnFailure(3);
                npgsqlOptions.CommandTimeout(30);
            }));

        // Repository registrations
        services.AddScoped<IAdminRepository, AdminRepository>();
        services.AddScoped<ICustomerRepository, CustomerRepository>();
        services.AddScoped<IRoleRepository, RoleRepository>();
        services.AddScoped<IPermissionRepository, PermissionRepository>();
        services.AddScoped<ICategoryGroupRepository, CategoryGroupRepository>();
        services.AddScoped<ICurrencyRepository, CurrencyRepository>();
        services.AddScoped<ICategoryRepository, CategoryRepository>();
        services.AddScoped<IWalletRepository, WalletRepository>();
        services.AddScoped<IWalletShareRepository, WalletShareRepository>();
        services.AddScoped<IAiUsageRepository, AiUsageRepository>();
        services.AddScoped<IBankLinkRepository, BankLinkRepository>();
        services.AddScoped<ITransactionRepository, TransactionRepository>();
        services.AddScoped<IBudgetRepository, BudgetRepository>();
        services.AddScoped<IRecurringRuleRepository, RecurringRuleRepository>();
        services.AddScoped<IEventRepository, EventRepository>();
        services.AddScoped<IAppNotificationRepository, AppNotificationRepository>();
        services.AddScoped<IReminderRepository, ReminderRepository>();
        services.AddScoped<ISyncRepository, SyncRepository>();
        services.AddScoped<ISubscriptionPlanRepository, SubscriptionPlanRepository>();
        services.AddScoped<ISubscriptionRepository, SubscriptionRepository>();
        services.AddScoped<IStorePurchaseRepository, StorePurchaseRepository>();
        services.AddScoped<IPaymentRepository, PaymentRepository>();
        services.AddScoped<IRefreshTokenRepository, RefreshTokenRepository>();
        services.AddScoped<IPasswordResetTokenRepository, PasswordResetTokenRepository>();
        services.AddScoped<IEmailVerificationCodeRepository, EmailVerificationCodeRepository>();
        services.AddScoped<IDashboardRepository, DashboardRepository>();
        services.AddScoped<ICustomerDeviceRepository, CustomerDeviceRepository>();

        return services;
    }
}
