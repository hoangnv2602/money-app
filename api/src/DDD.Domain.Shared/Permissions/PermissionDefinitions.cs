namespace DDD.Permissions;

/// <summary>
/// Nguồn sự thật duy nhất của danh sách quyền. Lập trình viên thêm quyền ở đây rồi
/// chạy seeder (<c>dotnet run --project src/DDD.DbMigrator -- seed</c>) để ghi vào DB.
/// Không tạo/sửa quyền từ web admin.
///
/// Quy ước tên: "{module}.{hành động}", chữ thường, ví dụ "customers.create".
/// Dùng hằng số trong <c>[RequirePermission(...)]</c> để đổi tên là compiler bắt được.
/// </summary>
public static class PermissionDefinitions
{
    public static class Customers
    {
        public const string Module = "Customers";
        public const string View = "customers.view";
        public const string Create = "customers.create";
        public const string Update = "customers.update";
        public const string Delete = "customers.delete";
    }

    public static class Transactions
    {
        public const string Module = "Transactions";
        public const string View = "transactions.view";
        public const string Create = "transactions.create";
        public const string Update = "transactions.update";
        public const string Delete = "transactions.delete";
    }

    public static class Budgets
    {
        public const string Module = "Budgets";
        public const string View = "budgets.view";
        public const string Create = "budgets.create";
        public const string Update = "budgets.update";
        public const string Delete = "budgets.delete";
    }

    public static class Categories
    {
        public const string Module = "Categories";
        public const string View = "categories.view";
        public const string Create = "categories.create";
        public const string Update = "categories.update";
        public const string Delete = "categories.delete";
    }

    public static class SubscriptionPlans
    {
        public const string Module = "Subscription Plans";
        public const string View = "subscription-plans.view";
        public const string Create = "subscription-plans.create";
        public const string Update = "subscription-plans.update";
        public const string Delete = "subscription-plans.delete";
    }

    public static class Payments
    {
        public const string Module = "Payments";
        public const string View = "payments.view";
        public const string Confirm = "payments.confirm";

        /// <summary>Đổi tài khoản nhận tiền; tách riêng để người đối soát không đổi được.</summary>
        public const string Configure = "payments.configure";
    }

    public static class Currencies
    {
        public const string Module = "Currencies";
        public const string View = "currencies.view";
        public const string Create = "currencies.create";
        public const string Update = "currencies.update";
        public const string Delete = "currencies.delete";
    }

    public static class AdminUsers
    {
        public const string Module = "Admin Users";
        public const string View = "admin-users.view";
        public const string Create = "admin-users.create";
        public const string Update = "admin-users.update";
        public const string Delete = "admin-users.delete";
    }

    public static class Roles
    {
        public const string Module = "Roles";
        public const string View = "roles.view";
        public const string Create = "roles.create";
        public const string Update = "roles.update";
        public const string Delete = "roles.delete";
    }

    public static class PermissionsModule
    {
        public const string Module = "Permissions";
        public const string View = "permissions.view";
    }

    public static class Dashboard
    {
        public const string Module = "Dashboard";
        public const string View = "dashboard.view";
    }

    /// <summary>Toàn bộ quyền kèm mô tả — seeder đọc đúng danh sách này.</summary>
    public static IReadOnlyList<PermissionDefinition> All { get; } =
    [
        new(Customers.View,   "Xem khách hàng",           Customers.Module),
        new(Customers.Create, "Thêm khách hàng",          Customers.Module),
        new(Customers.Update, "Sửa khách hàng",           Customers.Module),
        new(Customers.Delete, "Xoá khách hàng",           Customers.Module),

        new(Transactions.View,   "Xem giao dịch",          Transactions.Module),
        new(Transactions.Create, "Thêm giao dịch",         Transactions.Module),
        new(Transactions.Update, "Sửa giao dịch",          Transactions.Module),
        new(Transactions.Delete, "Xoá giao dịch",          Transactions.Module),

        new(Budgets.View,     "Xem ngân sách",             Budgets.Module),
        new(Budgets.Create,   "Thêm ngân sách",            Budgets.Module),
        new(Budgets.Update,   "Sửa ngân sách",             Budgets.Module),
        new(Budgets.Delete,   "Xoá ngân sách",             Budgets.Module),

        new(Categories.View,   "Xem danh mục",             Categories.Module),
        new(Categories.Create, "Thêm danh mục",            Categories.Module),
        new(Categories.Update, "Sửa danh mục",             Categories.Module),
        new(Categories.Delete, "Xoá danh mục",             Categories.Module),

        new(SubscriptionPlans.View,   "Xem gói thuê bao",  SubscriptionPlans.Module),
        new(SubscriptionPlans.Create, "Thêm gói thuê bao", SubscriptionPlans.Module),
        new(SubscriptionPlans.Update, "Sửa gói thuê bao",  SubscriptionPlans.Module),
        new(SubscriptionPlans.Delete, "Xoá gói thuê bao",  SubscriptionPlans.Module),

        new(Payments.View,      "Xem thanh toán",                Payments.Module),
        new(Payments.Confirm,   "Xác nhận đã nhận tiền",         Payments.Module),
        new(Payments.Configure, "Đổi tài khoản nhận tiền",       Payments.Module),

        new(Currencies.View,   "Xem đơn vị tiền tệ",       Currencies.Module),
        new(Currencies.Create, "Thêm đơn vị tiền tệ",      Currencies.Module),
        new(Currencies.Update, "Sửa đơn vị tiền tệ",       Currencies.Module),
        new(Currencies.Delete, "Xoá đơn vị tiền tệ",       Currencies.Module),

        new(AdminUsers.View,   "Xem tài khoản admin",      AdminUsers.Module),
        new(AdminUsers.Create, "Thêm tài khoản admin",     AdminUsers.Module),
        new(AdminUsers.Update, "Sửa tài khoản admin",      AdminUsers.Module),
        new(AdminUsers.Delete, "Xoá tài khoản admin",      AdminUsers.Module),

        new(Roles.View,   "Xem vai trò",                   Roles.Module),
        new(Roles.Create, "Thêm vai trò",                  Roles.Module),
        new(Roles.Update, "Sửa vai trò",                   Roles.Module),
        new(Roles.Delete, "Xoá vai trò",                   Roles.Module),

        new(PermissionsModule.View, "Xem danh sách quyền", PermissionsModule.Module),

        new(Dashboard.View, "Xem dashboard",               Dashboard.Module),
    ];
}

/// <param name="Name">Key duy nhất, ví dụ "customers.create".</param>
/// <param name="DisplayName">Tên hiển thị trên web admin.</param>
/// <param name="Module">Nhóm để gom trên giao diện.</param>
public record PermissionDefinition(string Name, string DisplayName, string Module);
