using DDD.Application.Common;
using DDD.Application.Dashboard;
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
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<ICustomerService, CustomerService>();
        services.AddScoped<ICategoryService, CategoryService>();
        services.AddScoped<IBookService, BookService>();
        services.AddScoped<IBudgetService, BudgetService>();
        services.AddScoped<ISubscriptionService, SubscriptionService>();
        services.AddScoped<IWalletService, WalletService>();
        services.AddScoped<IRecurringRuleService, RecurringRuleService>();
        services.AddScoped<IPaymentService, PaymentService>();
        services.AddScoped<ITransactionService, TransactionService>();
        services.AddScoped<IPermissionService, PermissionService>();
        services.AddScoped<IRoleService, RoleService>();
        services.AddScoped<IAdminUserService, AdminUserService>();
        services.AddScoped<IDashboardService, DashboardService>();

        return services;
    }
}