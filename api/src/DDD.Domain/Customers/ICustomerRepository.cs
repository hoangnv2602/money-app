namespace DDD.Customers;

public interface ICustomerRepository
{
    Task<Customer?> GetByIdAsync(Guid id);
    Task<Customer?> GetByEmailAsync(string email);
    /// <summary>Tên hiển thị theo id; tài khoản đã xoá thì không có trong kết quả.</summary>
    Task<IReadOnlyDictionary<Guid, string>> GetNamesAsync(IReadOnlyCollection<Guid> ids);

    Task<List<Customer>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null);
    Task<int> GetTotalCountAsync(string? search = null, string? status = null);
    Task<Customer> AddAsync(Customer customer);
    Task UpdateAsync(Customer customer);
    Task MarkEmailVerifiedAsync(Guid id);
    Task DeleteAsync(Guid id);
}
