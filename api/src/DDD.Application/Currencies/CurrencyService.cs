using DDD.Common;
using DDD.Localization;

namespace DDD.Currencies;

/// <summary>
/// Danh sách đơn vị tiền tệ app cho phép chọn khi tạo ví. Trước đây là danh sách cố định
/// trong code; giờ lưu DB để admin thêm/sửa/tắt được từ web admin mà không cần deploy lại.
/// </summary>
public class CurrencyService : ICurrencyService
{
    private readonly ICurrencyRepository _repository;
    private readonly ResourceGuard _guard;

    public CurrencyService(ICurrencyRepository repository, ResourceGuard guard)
    {
        _repository = repository;
        _guard = guard;
    }

    public async Task<List<CurrencyDto>> GetActiveAsync()
    {
        var currencies = await _repository.GetActiveAsync();
        return currencies.Select(MapToDto).ToList();
    }

    public async Task<PagedResult<CurrencyDto>> GetAllPagedAsync(int page = 1, int pageSize = 10, string? search = null)
    {
        _guard.EnsureAdmin();

        var (items, total) = await _repository.GetAllPagedAsync(page, pageSize, search);
        return new PagedResult<CurrencyDto>(items.Select(MapToDto).ToList(), page, pageSize, total);
    }

    public async Task<CurrencyDto?> GetByIdAsync(Guid id)
    {
        _guard.EnsureAdmin();

        var currency = await _repository.GetByIdAsync(id);
        return currency == null ? null : MapToDto(currency);
    }

    public async Task<CurrencyDto> CreateAsync(CreateCurrencyRequest request)
    {
        _guard.EnsureAdmin();

        if (string.IsNullOrWhiteSpace(request.Code))
            throw new ArgumentException(Lang.Pick("Mã đơn vị tiền tệ không được để trống.", "Currency code can't be empty."));
        if (string.IsNullOrWhiteSpace(request.Name))
            throw new ArgumentException(Lang.Pick("Tên đơn vị tiền tệ không được để trống.", "Currency name can't be empty."));
        if (string.IsNullOrWhiteSpace(request.Symbol))
            throw new ArgumentException(Lang.Pick(
                "Ký hiệu đơn vị tiền tệ không được để trống.",
                "Currency symbol can't be empty."));

        var code = request.Code.Trim().ToUpperInvariant();

        if (await _repository.GetByCodeAsync(code) != null)
            throw new ArgumentException(Lang.Pick(
                $"Đơn vị tiền tệ \"{code}\" đã tồn tại.",
                $"Currency \"{code}\" already exists."));

        var currency = new Currency
        {
            Code = code,
            Name = request.Name.Trim(),
            Symbol = request.Symbol.Trim(),
            SortOrder = request.SortOrder
        };

        await _repository.AddAsync(currency);
        return MapToDto(currency);
    }

    public async Task<CurrencyDto> UpdateAsync(Guid id, UpdateCurrencyRequest request)
    {
        _guard.EnsureAdmin();

        var currency = await _repository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy đơn vị tiền tệ.", "Currency not found."));

        if (request.Name != null) currency.Name = request.Name.Trim();
        if (request.Symbol != null) currency.Symbol = request.Symbol.Trim();
        if (request.IsActive.HasValue) currency.IsActive = request.IsActive.Value;
        if (request.SortOrder.HasValue) currency.SortOrder = request.SortOrder;

        await _repository.UpdateAsync(currency);
        return MapToDto(currency);
    }

    public async Task DeleteAsync(Guid id)
    {
        _guard.EnsureAdmin();

        if (await _repository.GetByIdAsync(id) == null)
            throw new KeyNotFoundException(Lang.Pick("Không tìm thấy đơn vị tiền tệ.", "Currency not found."));

        await _repository.DeleteAsync(id);
    }

    private static CurrencyDto MapToDto(Currency currency)
    {
        return new CurrencyDto
        {
            Id = currency.Id,
            Code = currency.Code,
            Name = currency.Name,
            Symbol = currency.Symbol,
            IsActive = currency.IsActive,
            SortOrder = currency.SortOrder,
            CreatedAt = currency.CreatedAt
        };
    }
}
