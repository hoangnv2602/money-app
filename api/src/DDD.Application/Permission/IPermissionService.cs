namespace DDD.Application.Permission;

public interface IPermissionService
{
    Task<IEnumerable<PermissionDto>> GetAllAsync();
    Task<PermissionDto?> GetByIdAsync(Guid id);
    Task<PermissionDto> CreateAsync(CreatePermissionRequest request);
    Task<PermissionDto> UpdateAsync(Guid id, UpdatePermissionRequest request);
    Task DeleteAsync(Guid id);
}
