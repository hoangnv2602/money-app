using DDD.Application.Common;
using DDD.Application.Contracts.Notification;
using DDD.Application.Auth;
using DDD.Application.Customer;
using DDD.Application.Category;
using DDD.Application.Book;
using DDD.Application.Budget;
using DDD.Application.Subscription;
using DDD.Application.Wallet;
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

        // Application Services
        services.AddScoped<AuthService>();
        services.AddScoped<CustomerService>();
        services.AddScoped<CategoryService>();
        services.AddScoped<BookService>();
        services.AddScoped<BudgetService>();
        services.AddScoped<SubscriptionService>();
        services.AddScoped<WalletService>();
        services.AddScoped<RecurringRuleService>();
        services.AddScoped<PaymentService>();
        services.AddScoped<TransactionService>();
        services.AddScoped<IPermissionService, PermissionService>();
        services.AddScoped<RoleService>();
        services.AddScoped<AdminUserService>();

        return services;
    }
}