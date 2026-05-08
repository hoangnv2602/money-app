using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IAdminRepository
{
    Task<Admin?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Admin?> GetByEmailAsync(string email, CancellationToken ct = default);
    Task<Admin?> GetByPhoneNumberAsync(string phoneNumber, CancellationToken ct = default);
    Task<Admin?> GetByEmailVerificationTokenAsync(string token, CancellationToken ct = default);
    Task<Admin?> GetByPasswordResetTokenAsync(string token, CancellationToken ct = default);
    Task<(IEnumerable<Admin> Admins, int Total)> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<int> GetCountAsync(string? search, CancellationToken ct = default);
    Task<Admin> AddAsync(Admin admin, CancellationToken ct = default);
    Task UpdateAsync(Admin admin, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
    Task<bool> EmailExistsAsync(string email, CancellationToken ct = default);
    Task<IEnumerable<string>> GetPermissionCodesAsync(int adminId, CancellationToken ct = default);
}