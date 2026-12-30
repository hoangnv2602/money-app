using DDD.EntityFrameworkCore.Seeders;
using DDD.EntityFrameworkCore;
using DDD.Infrastructure.Auth;
using DDD.Roles;
using Microsoft.EntityFrameworkCore.Design;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;

/// <summary>
/// Công cụ dòng lệnh cho database.
///
///   dotnet run --project src/DDD.DbMigrator            # chạy migration rồi seed
///   dotnet run --project src/DDD.DbMigrator -- migrate # chỉ chạy migration
///   dotnet run --project src/DDD.DbMigrator -- seed    # chỉ seed permission/role
///   dotnet run --project src/DDD.DbMigrator -- demo    # dựng dữ liệu mẫu cho 1 khách hàng
///
/// Connection string lấy theo thứ tự: tham số --connection, biến môi trường
/// ConnectionStrings__DefaultConnection, rồi appsettings của DDD.HttpApi.Host.
/// </summary>
public class Program
{
    public static async Task<int> Main(string[] args)
    {
        var command = args.FirstOrDefault(a => !a.StartsWith("--")) ?? "all";
        var connectionString = ConnectionStringResolver.Resolve(args);

        var options = new DbContextOptionsBuilder<AppDbContext>()
            .UseNpgsql(connectionString)
            .Options;

        await using var context = new AppDbContext(options);

        try
        {
            switch (command)
            {
                case "migrate":
                    await MigrateAsync(context);
                    break;

                case "seed":
                    await SeedAsync(context);
                    break;

                case "demo":
                    // Áp migration trước: seed vào schema cũ thì hoặc nổ giữa chừng, hoặc
                    // âm thầm bỏ qua cột mới và để lại dữ liệu mẫu không đúng.
                    await MigrateAsync(context);
                    await SeedDemoAsync(context);
                    // Đơn vị tiền tệ là dữ liệu hệ thống, không riêng của khách hàng demo —
                    // thiếu bước này thì bảng chọn tiền tệ lúc tạo ví trống trơn trên một
                    // DB chỉ mới chạy "-- demo" (chưa từng chạy "seed"/"all").
                    await new CurrencySeeder(context).SeedAsync();
                    break;

                case "all":
                    await MigrateAsync(context);
                    await SeedAsync(context);
                    break;

                default:
                    Console.WriteLine($"Lệnh không hợp lệ: {command}. Dùng: migrate | seed | demo | all");
                    return 1;
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Thất bại: {ex.Message}");
            return 1;
        }

        return 0;
    }

    private static async Task MigrateAsync(AppDbContext context)
    {
        var pending = (await context.Database.GetPendingMigrationsAsync()).ToList();
        if (pending.Count == 0)
        {
            Console.WriteLine("Migration: đã cập nhật, không có gì phải chạy.");
            return;
        }

        Console.WriteLine($"Migration: đang áp dụng {pending.Count} bản...");
        foreach (var migration in pending)
        {
            Console.WriteLine($"  - {migration}");
        }

        await context.Database.MigrateAsync();
        Console.WriteLine("Migration: xong.");
    }

    /// <summary>
    /// Dữ liệu mẫu cho một khách hàng: ví, danh mục, giao dịch (gồm cả chuyển tiền),
    /// ngân sách, giao dịch định kỳ, mục tiêu, nhắc nhở và gói thuê bao.
    /// Chạy lại được nhiều lần — mỗi lần dựng lại từ đầu theo tháng hiện tại.
    /// </summary>
    private static async Task SeedDemoAsync(AppDbContext context)
    {
        var hasher = new PasswordHasher();
        var result = await new DemoDataSeeder(context, hasher.Hash).SeedAsync();

        Console.WriteLine("Dữ liệu mẫu đã sẵn sàng:");
        Console.WriteLine($"  Đăng nhập : {result.Email} / {result.Password}");
        Console.WriteLine($"  CustomerId: {result.CustomerId}");
        Console.WriteLine($"  Ví        : {result.Wallets}");
        Console.WriteLine($"  Giao dịch : {result.Transactions}");
        Console.WriteLine($"  Ngân sách : {result.Budgets}");
    }

    private static async Task SeedAsync(AppDbContext context)
    {
        var permissionResult = await new PermissionSeeder(context).SeedAsync();

        Console.WriteLine("Permissions:");
        if (permissionResult.HasChanges)
        {
            foreach (var name in permissionResult.Added) Console.WriteLine($"  + thêm     {name}");
            foreach (var name in permissionResult.Updated) Console.WriteLine($"  ~ cập nhật {name}");
            foreach (var name in permissionResult.Removed) Console.WriteLine($"  - gỡ       {name}");
        }
        else
        {
            Console.WriteLine("  không có thay đổi.");
        }

        var roleSeeder = new RoleSeeder(context);
        var superAdmin = await roleSeeder.SeedSuperAdminAsync();
        var assigned = await roleSeeder.AssignSuperAdminToOrphanAdminsAsync(superAdmin.Id);

        Console.WriteLine($"Role: '{RoleSeeder.SuperAdminRoleName}' (loại All) đã sẵn sàng.");
        if (assigned > 0)
        {
            Console.WriteLine($"  gán cho {assigned} admin chưa có vai trò.");
        }

        var total = await context.Permissions.CountAsync();
        Console.WriteLine($"Tổng số quyền trong DB: {total}.");

        var addedCurrencies = await new CurrencySeeder(context).SeedAsync();
        Console.WriteLine(addedCurrencies > 0
            ? $"Đơn vị tiền tệ: đã thêm {addedCurrencies} đơn vị mặc định."
            : "Đơn vị tiền tệ: đã có sẵn, không có gì phải thêm.");
    }
}

internal static class ConnectionStringResolver
{
    public static string Resolve(string[] args)
    {
        var fromArgs = args
            .SkipWhile(a => a != "--connection")
            .Skip(1)
            .FirstOrDefault();

        if (!string.IsNullOrWhiteSpace(fromArgs))
            return fromArgs;

        var fromEnv = Environment.GetEnvironmentVariable("ConnectionStrings__DefaultConnection");
        if (!string.IsNullOrWhiteSpace(fromEnv))
            return fromEnv;

        var environment = Environment.GetEnvironmentVariable("ASPNETCORE_ENVIRONMENT") ?? "Development";
        var hostPath = Path.GetFullPath(
            Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "DDD.HttpApi.Host"));

        var configuration = new ConfigurationBuilder()
            .SetBasePath(hostPath)
            .AddJsonFile("appsettings.json", optional: true)
            .AddJsonFile($"appsettings.{environment}.json", optional: true)
            .AddEnvironmentVariables()
            .Build();

        return configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException(
                "Không tìm thấy connection string. Truyền --connection \"...\" hoặc đặt biến môi trường " +
                "ConnectionStrings__DefaultConnection.");
    }
}

/// <summary>Dùng cho các lệnh design-time của EF Core (dotnet ef ...).</summary>
public class AppDbContextFactory : IDesignTimeDbContextFactory<AppDbContext>
{
    public AppDbContext CreateDbContext(string[] args)
    {
        var optionsBuilder = new DbContextOptionsBuilder<AppDbContext>();
        optionsBuilder.UseNpgsql(ConnectionStringResolver.Resolve(args));
        return new AppDbContext(optionsBuilder.Options);
    }
}
