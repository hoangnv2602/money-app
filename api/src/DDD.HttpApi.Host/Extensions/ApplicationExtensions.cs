using DDD.Application.Common;
using DDD.Application.Dashboard;
using DDD.Application.Contracts.Notification;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Authorization;
using DDD.Application.Auth;
using DDD.Application.Customer;
using DDD.Application.Category;
using DDD.Application.Budget;
using DDD.Application.Subscription;
using DDD.Application.Wallet;
using DDD.Application.Goal;
using DDD.Application.Reminder;
using DDD.Application.Sync;
using DDD.Application.RecurringRule;
using DDD.Application.Payment;
using DDD.Application.Transaction;
using DDD.Application.Permission;
using DDD.Application.Role;
using DDD.Application.AdminUser;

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
        services.AddScoped<ICustomerService, CustomerService>();
        services.AddScoped<ICategoryService, CategoryService>();
        services.AddScoped<IBudgetService, BudgetService>();
        services.AddScoped<ISubscriptionService, SubscriptionService>();
        services.AddScoped<IWalletService, WalletService>();
        services.AddScoped<IRecurringRuleService, RecurringRuleService>();
        services.AddScoped<IGoalService, GoalService>();
        services.AddScoped<IReminderService, ReminderService>();
        services.AddScoped<ISyncService, SyncService>();
        services.AddScoped<IPaymentService, PaymentService>();
        services.AddScoped<ITransactionService, TransactionService>();
        services.AddScoped<IPermissionService, PermissionService>();
        services.AddScoped<IRoleService, RoleService>();
        services.AddScoped<IAdminUserService, AdminUserService>();
        services.AddScoped<IDashboardService, DashboardService>();

        return services;
    }
}