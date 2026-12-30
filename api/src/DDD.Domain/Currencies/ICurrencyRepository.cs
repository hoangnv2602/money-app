namespace DDD.Currencies;

public interface ICurrencyRepository
{
    Task<Currency?> GetByIdAsync(Guid id);

    Task<Currency?> GetByCodeAsync(string code);

    /// <summary>Danh sách công khai cho app người dùng cuối — chỉ đơn vị đang bật.</summary>
    Task<List<Currency>> GetActiveAsync();

    Task<(IEnumerable<Currency> items, int total)> GetAllPagedAsync(int page = 1, int pageSize = 10, string? search = null);

    Task<Currency> AddAsync(Currency currency);

    Task UpdateAsync(Currency currency);

    Task DeleteAsync(Guid id);
}
