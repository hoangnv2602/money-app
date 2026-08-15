using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;
using DDD.EntityFrameworkCore;

public class Program
{
    public static void Main(string[] args)
    {
        Console.WriteLine("EF Core DbMigrator ready.");
    }
}

public class AppDbContextFactory : IDesignTimeDbContextFactory<AppDbContext>
{
    public AppDbContext CreateDbContext(string[] args)
    {
        // Chỉ dùng lúc design-time (dotnet ef ...). Truyền connection string qua
        // tham số đầu tiên để chạy trên DB khác; mặc định khớp cấu hình Development.
        var connectionString = args.Length > 0 ? args[0]
            : "Host=localhost;Port=5432;Database=supperapp;Username=postgres;Password=Password123!";

        var optionsBuilder = new DbContextOptionsBuilder<AppDbContext>();
        optionsBuilder.UseNpgsql(connectionString);
        return new AppDbContext(optionsBuilder.Options);
    }
}