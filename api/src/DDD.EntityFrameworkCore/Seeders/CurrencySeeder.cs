using DDD.Currencies;
using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Seeders;

/// <summary>
/// Thêm ba đơn vị tiền tệ mặc định (VND/USD/EUR) nếu bảng còn trống — chỉ thêm, không
/// sửa/xoá. Khác <see cref="PermissionSeeder"/>: admin quản lý danh sách này qua web
/// admin sau khi seed lần đầu, chạy lại seeder không được ghi đè lựa chọn của admin
/// (đổi tên, tắt, thêm đơn vị mới).
/// </summary>
public class CurrencySeeder
{
    private readonly AppDbContext _context;

    public CurrencySeeder(AppDbContext context)
    {
        _context = context;
    }

    public async Task<int> SeedAsync(CancellationToken cancellationToken = default)
    {
        var defaults = new[]
        {
            new Currency { Code = "VND", Name = "Việt Nam Đồng", Symbol = "₫", SortOrder = 1 },
            new Currency { Code = "USD", Name = "Đô la Mỹ", Symbol = "$", SortOrder = 2 },
            new Currency { Code = "EUR", Name = "Euro", Symbol = "€", SortOrder = 3 },
        };

        var existingCodes = await _context.Currencies.Select(c => c.Code).ToListAsync(cancellationToken);
        var missing = defaults.Where(c => !existingCodes.Contains(c.Code)).ToList();

        if (missing.Count > 0)
        {
            _context.Currencies.AddRange(missing);
            await _context.SaveChangesAsync(cancellationToken);
        }

        return missing.Count;
    }
}
