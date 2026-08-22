using DDD.Common;

namespace DDD.Permissions;

/// <summary>
/// Chỉ đọc. Danh sách quyền do lập trình viên khai trong PermissionDefinitions và
/// seeder ghi vào DB — web admin không tạo/sửa/xoá quyền.
/// </summary>
public interface IPermissionService
{
    Task<PagedResult<PermissionDto>> GetAllAsync(
        int page = 1,
        int pageSize = 10,
        string? search = null,
        string? module = null);

    Task<PermissionDto?> GetByIdAsync(Guid id);
}
