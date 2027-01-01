using DDD.Common;

namespace DDD.AdminUsers;

public interface IAdminRepository
{
    Task<Admin?> GetByIdAsync(Guid id);
    Task<Admin?> GetByEmailAsync(string email);
    Task<PaginatedResult<Admin>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null);

    /// <summary>Email của những quản trị viên đang hoạt động có quyền này, kể cả vai trò toàn quyền.</summary>
    Task<List<string>> GetEmailsWithPermissionAsync(string permission);

    Task<Admin> AddAsync(Admin admin);
    Task UpdateAsync(Admin admin);
    Task DeleteAsync(Guid id);
}
