namespace DDD.ExchangeRates;

public interface IExchangeRateService
{
    /// <summary>
    /// Tỉ giá quy đổi 1 đơn vị <paramref name="from"/> sang <paramref name="to"/>. Chỉ
    /// để hỗ trợ nhập số trên app — không dùng để tính lại số dư hay tổng đã lưu.
    /// </summary>
    Task<ExchangeRateDto> GetRateAsync(string from, string to);
}
