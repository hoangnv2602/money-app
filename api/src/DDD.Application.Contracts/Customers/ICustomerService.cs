
namespace DDD.Customers;

public interface ICustomerService
{
    Task<CustomerDto?> GetByIdAsync(Guid id);
    Task<List<CustomerDto>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null);
    Task<int> GetTotalCountAsync(string? search = null, string? status = null);
    Task<CustomerDto> CreateAsync(CreateCustomerRequest request);
    Task<CustomerDto> UpdateAsync(Guid id, UpdateCustomerRequest request);
    Task DeleteAsync(Guid id);
}
