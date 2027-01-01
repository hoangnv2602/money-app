namespace DDD.Customers;

public interface ICustomerRepository
{
    Task<Customer?> GetByIdAsync(Guid id);
    Task<Customer?> GetByEmailAsync(string email);

    /// <summary>
    /// Người đã chứng minh giữ hộp thư này, không phân biệt hoa thường: tài khoản lưu email
    /// đúng như lúc gõ, còn lời mời lưu chữ thường.
    /// </summary>
    Task<Customer?> GetVerifiedByEmailAsync(string normalizedEmail);

    /// <summary>Tên hiển thị theo id; tài khoản đã xoá thì không có trong kết quả.</summary>
    Task<IReadOnlyDictionary<Guid, string>> GetNamesAsync(IReadOnlyCollection<Guid> ids);

    Task<List<Customer>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null);
    Task<int> GetTotalCountAsync(string? search = null, string? status = null);
    Task<Customer> AddAsync(Customer customer);
    Task UpdateAsync(Customer customer);
    Task MarkEmailVerifiedAsync(Guid id);

    Task<string?> GetTimeZoneAsync(Guid id);

    /// <summary>Chỉ ghi khi khác với lần trước.</summary>
    Task SetTimeZoneAsync(Guid id, string timeZone);

    Task<string?> GetLanguageAsync(Guid id);

    /// <summary>Chỉ ghi khi khác với lần trước.</summary>
    Task SetLanguageAsync(Guid id, string language);

    Task DeleteAsync(Guid id);
}
