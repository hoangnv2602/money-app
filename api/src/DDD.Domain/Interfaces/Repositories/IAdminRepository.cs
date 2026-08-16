using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IAdminRepository
{
    Task<Admin?> GetByIdAsync(Guid id);
    Task<Admin?> GetByEmailAsync(string email);
    Task<PaginatedResult<Admin>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null);
    Task<Admin> AddAsync(Admin admin);
    Task UpdateAsync(Admin admin);
    Task DeleteAsync(Guid id);
}
