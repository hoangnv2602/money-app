using DDD.Common;

namespace DDD.AdminUsers;

public interface IAdminUserService
{
    Task<PagedResult<AdminUserDto>> GetAllAsync(
        int page = 1,
        int pageSize = 10,
        string? search = null,
        string? status = null);

    Task<AdminUserDto?> GetByIdAsync(Guid id);

    /// <exception cref="ArgumentException">Email đã có người dùng.</exception>
    Task<AdminUserDto> CreateAsync(CreateAdminUserRequest request);

    /// <exception cref="KeyNotFoundException">Không có tài khoản quản trị nào với id này.</exception>
    /// <exception cref="ArgumentException">Email mới đã có người dùng.</exception>
    Task<AdminUserDto> UpdateAsync(Guid id, UpdateAdminUserRequest request);

    Task DeleteAsync(Guid id);
}
