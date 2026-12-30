namespace DDD.Customers;

public interface ICustomerRepository
{
    Task<Customer?> GetByIdAsync(Guid id);
    Task<Customer?> GetByEmailAsync(string email);
    Task<List<Customer>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null);
    Task<int> GetTotalCountAsync(string? search = null, string? status = null);
    Task<Customer> AddAsync(Customer customer);
    Task UpdateAsync(Customer customer);
    Task DeleteAsync(Guid id);
}
