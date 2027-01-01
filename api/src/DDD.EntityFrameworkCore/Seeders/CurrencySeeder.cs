using DDD.Currencies;
using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Seeders;

/// <summary>
/// Thêm những loại tiền mặc định còn thiếu — chỉ thêm, không sửa/xoá. Không có loại tiền ba số lẻ (KWD, BHD...):
/// số tiền lưu decimal(18,2) nên chữ số cuối sẽ mất. Khác <see cref="PermissionSeeder"/>: admin quản lý danh sách này qua web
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
            new Currency { Code = "GBP", Name = "Bảng Anh", Symbol = "£", SortOrder = 4 },
            new Currency { Code = "JPY", Name = "Yên Nhật", Symbol = "¥", SortOrder = 5 },
            new Currency { Code = "KRW", Name = "Won Hàn Quốc", Symbol = "₩", SortOrder = 6 },
            new Currency { Code = "CNY", Name = "Nhân dân tệ", Symbol = "¥", SortOrder = 7 },
            new Currency { Code = "TWD", Name = "Đô la Đài Loan", Symbol = "NT$", SortOrder = 8 },
            new Currency { Code = "HKD", Name = "Đô la Hồng Kông", Symbol = "HK$", SortOrder = 9 },
            new Currency { Code = "SGD", Name = "Đô la Singapore", Symbol = "S$", SortOrder = 10 },
            new Currency { Code = "THB", Name = "Baht Thái", Symbol = "฿", SortOrder = 11 },
            new Currency { Code = "MYR", Name = "Ringgit Malaysia", Symbol = "RM", SortOrder = 12 },
            new Currency { Code = "IDR", Name = "Rupiah Indonesia", Symbol = "Rp", SortOrder = 13 },
            new Currency { Code = "PHP", Name = "Peso Philippines", Symbol = "₱", SortOrder = 14 },
            new Currency { Code = "INR", Name = "Rupee Ấn Độ", Symbol = "₹", SortOrder = 15 },
            new Currency { Code = "AUD", Name = "Đô la Úc", Symbol = "A$", SortOrder = 16 },
            new Currency { Code = "NZD", Name = "Đô la New Zealand", Symbol = "NZ$", SortOrder = 17 },
            new Currency { Code = "CAD", Name = "Đô la Canada", Symbol = "C$", SortOrder = 18 },
            new Currency { Code = "CHF", Name = "Franc Thuỵ Sĩ", Symbol = "CHF", SortOrder = 19 },
            new Currency { Code = "SEK", Name = "Krona Thuỵ Điển", Symbol = "kr", SortOrder = 20 },
            new Currency { Code = "NOK", Name = "Krone Na Uy", Symbol = "kr", SortOrder = 21 },
            new Currency { Code = "DKK", Name = "Krone Đan Mạch", Symbol = "kr", SortOrder = 22 },
            new Currency { Code = "PLN", Name = "Zloty Ba Lan", Symbol = "zł", SortOrder = 23 },
            new Currency { Code = "CZK", Name = "Koruna Séc", Symbol = "Kč", SortOrder = 24 },
            new Currency { Code = "TRY", Name = "Lira Thổ Nhĩ Kỳ", Symbol = "₺", SortOrder = 25 },
            new Currency { Code = "AED", Name = "Dirham UAE", Symbol = "د.إ", SortOrder = 26 },
            new Currency { Code = "SAR", Name = "Riyal Ả Rập Xê Út", Symbol = "﷼", SortOrder = 27 },
            new Currency { Code = "ZAR", Name = "Rand Nam Phi", Symbol = "R", SortOrder = 28 },
            new Currency { Code = "BRL", Name = "Real Brazil", Symbol = "R$", SortOrder = 29 },
            new Currency { Code = "MXN", Name = "Peso Mexico", Symbol = "MX$", SortOrder = 30 },
            new Currency { Code = "RUB", Name = "Rúp Nga", Symbol = "₽", SortOrder = 31 },
            new Currency { Code = "UAH", Name = "Hryvnia Ukraina", Symbol = "₴", SortOrder = 32 },
            new Currency { Code = "HUF", Name = "Forint Hungary", Symbol = "Ft", SortOrder = 33 },
            new Currency { Code = "RON", Name = "Leu Romania", Symbol = "lei", SortOrder = 34 },
            new Currency { Code = "RSD", Name = "Dinar Serbia", Symbol = "дин.", SortOrder = 35 },
            new Currency { Code = "ILS", Name = "Shekel Israel", Symbol = "₪", SortOrder = 36 },
            new Currency { Code = "EGP", Name = "Bảng Ai Cập", Symbol = "E£", SortOrder = 37 },
            new Currency { Code = "ARS", Name = "Peso Argentina", Symbol = "AR$", SortOrder = 38 },
            new Currency { Code = "CLP", Name = "Peso Chile", Symbol = "CL$", SortOrder = 39 },
            new Currency { Code = "COP", Name = "Peso Colombia", Symbol = "CO$", SortOrder = 40 },
            new Currency { Code = "PEN", Name = "Sol Peru", Symbol = "S/", SortOrder = 41 },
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
