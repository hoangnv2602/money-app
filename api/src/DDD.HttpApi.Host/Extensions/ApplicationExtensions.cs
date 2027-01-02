using DDD.Abstractions;
using DDD.AdminUsers;
using DDD.Assistant;
using DDD.Auth;
using DDD.BankLinks;
using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.Currencies;
using DDD.Customers;
using DDD.Dashboard;
using DDD.Devices;
using DDD.ExchangeRates;
using DDD.Notifications;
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

namespace DDD.HttpApi.Host.Extensions;

public static class ApplicationExtensions
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        // Ownership checks shared by the application services
        services.AddScoped<ResourceGuard>();

        // IPermissionChecker dùng cho [RequirePermission] filter ở HttpApi.Host
        services.AddScoped<IPermissionChecker, PermissionChecker>();

        // Application Services
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<IEmailCodeService, EmailCodeService>();
        services.AddScoped<IEmailVerificationService, EmailVerificationService>();
        services.AddScoped<ICustomerService, CustomerService>();
        services.AddScoped<ICategoryService, CategoryService>();
        services.AddScoped<IBudgetService, BudgetService>();
        services.AddScoped<ISubscriptionService, SubscriptionService>();
        services.AddScoped<IPlanLimitService, PlanLimitService>();
        services.AddScoped<IWalletService, WalletService>();
        services.AddScoped<IWalletShareService, WalletShareService>();
        services.AddScoped<IRecurringRuleService, RecurringRuleService>();
        services.AddScoped<IEventService, EventService>();
        services.AddScoped<IAppNotificationService, AppNotificationService>();
        services.AddScoped<IReminderService, ReminderService>();
        services.AddScoped<ISyncService, SyncService>();
        services.AddScoped<IStorePurchaseService, StorePurchaseService>();
        services.AddScoped<IPaymentService, PaymentService>();
        services.AddScoped<ITransactionService, TransactionService>();
        services.AddScoped<ITransactionPhotoService, TransactionPhotoService>();
        services.AddScoped<IPermissionService, PermissionService>();
        services.AddScoped<IRoleService, RoleService>();
        services.AddScoped<IAdminUserService, AdminUserService>();
        services.AddScoped<IDashboardService, DashboardService>();
        services.AddScoped<ICustomerDeviceService, CustomerDeviceService>();
        services.AddSingleton<WalletActivityQueue>();
        services.AddScoped<IPushDispatchService, PushDispatchService>();
        services.AddScoped<IExchangeRateService, ExchangeRateService>();
        services.AddScoped<ICurrencyService, CurrencyService>();
        services.AddScoped<AssistantTools>();
        services.AddScoped<IAssistantService, AssistantService>();
        services.AddScoped<IBankLinkService, BankLinkService>();

        return services;
    }
}
