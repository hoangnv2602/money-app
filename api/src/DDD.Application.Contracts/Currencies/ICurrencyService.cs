using DDD.Common;

namespace DDD.Currencies;

public interface ICurrencyService
{
    /// <summary>Danh sách công khai cho app người dùng cuối — chỉ đơn vị đang bật, dùng
    /// để dựng bảng chọn khi tạo ví.</summary>
    Task<List<CurrencyDto>> GetActiveAsync();

    /// <summary>Chỉ admin: cả đơn vị đã tắt, có phân trang/tìm kiếm.</summary>
    Task<PagedResult<CurrencyDto>> GetAllPagedAsync(int page = 1, int pageSize = 10, string? search = null);

    Task<CurrencyDto?> GetByIdAsync(Guid id);

    /// <exception cref="ArgumentException">Mã đơn vị tiền tệ đã tồn tại, hoặc thiếu trường bắt buộc.</exception>
    Task<CurrencyDto> CreateAsync(CreateCurrencyRequest request);

    /// <exception cref="KeyNotFoundException">Không tìm thấy đơn vị tiền tệ.</exception>
    Task<CurrencyDto> UpdateAsync(Guid id, UpdateCurrencyRequest request);

    /// <exception cref="KeyNotFoundException">Không tìm thấy đơn vị tiền tệ.</exception>
    Task DeleteAsync(Guid id);
}
