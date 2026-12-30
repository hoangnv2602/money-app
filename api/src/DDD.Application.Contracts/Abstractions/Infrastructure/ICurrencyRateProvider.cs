namespace DDD.Abstractions.Infrastructure;

/// <summary>
/// Nguồn tỉ giá quy đổi bên ngoài. Chỉ phục vụ việc gợi ý số tiền khi nhập liệu —
/// app không dùng giá trị này để tính lại số dư hay tổng đã lưu (xem "Ba quy tắc về
/// tiền" ở CLAUDE.md: app không cộng hai loại tiền với nhau).
/// </summary>
public interface ICurrencyRateProvider
{
    /// <summary>Tỉ giá quy đổi 1 đơn vị <paramref name="from"/> sang <paramref name="to"/>.</summary>
    Task<decimal> GetRateAsync(string from, string to, CancellationToken cancellationToken = default);
}
