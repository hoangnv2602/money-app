using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface ICustomerRepository
{
    Task<Customer?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Customer?> GetByEmailAsync(string email, CancellationToken ct = default);
    Task<Customer?> GetByPhoneNumberAsync(string phoneNumber, CancellationToken ct = default);
    Task<Customer?> GetByEmailVerificationTokenAsync(string token, CancellationToken ct = default);
    Task<(IEnumerable<Customer> Customers, int Total)> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<Customer> AddAsync(Customer customer, CancellationToken ct = default);
    Task UpdateAsync(Customer customer, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
    Task<bool> EmailExistsAsync(string email, CancellationToken ct = default);
    Task<bool> PhoneExistsAsync(string phoneNumber, CancellationToken ct = default);
    Task UpdateFcmTokenAsync(int customerId, string fcmToken, CancellationToken ct = default);
}