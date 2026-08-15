using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Permission;

// DTOs
public class PermissionDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string Module { get; set; } = string.Empty;
    public bool CanView { get; set; }
    public bool CanCreate { get; set; }
    public bool CanUpdate { get; set; }
    public bool CanDelete { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreatePermissionRequest
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string Module { get; set; } = string.Empty;
    public bool CanView { get; set; } = true;
    public bool CanCreate { get; set; } = true;
    public bool CanUpdate { get; set; } = true;
    public bool CanDelete { get; set; } = true;
}

public class UpdatePermissionRequest
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public string? Module { get; set; }
    public bool? CanView { get; set; }
    public bool? CanCreate { get; set; }
    public bool? CanUpdate { get; set; }
    public bool? CanDelete { get; set; }
}

public interface IPermissionService
{
    Task<IEnumerable<PermissionDto>> GetAllAsync();
    Task<PermissionDto?> GetByIdAsync(Guid id);
    Task<PermissionDto> CreateAsync(CreatePermissionRequest request);
    Task<PermissionDto> UpdateAsync(Guid id, UpdatePermissionRequest request);
    Task DeleteAsync(Guid id);
}

public class PermissionService : IPermissionService
{
    private readonly IPermissionRepository _permissionRepository;

    public PermissionService(IPermissionRepository permissionRepository)
    {
        _permissionRepository = permissionRepository;
    }

    public async Task<IEnumerable<PermissionDto>> GetAllAsync()
    {
        var permissions = await _permissionRepository.GetAllAsync();
        return permissions.Select(MapToDto);
    }

    public async Task<PermissionDto?> GetByIdAsync(Guid id)
    {
        var permission = await _permissionRepository.GetByIdAsync(id);
        return permission == null ? null : MapToDto(permission);
    }

    public async Task<PermissionDto> CreateAsync(CreatePermissionRequest request)
    {
        var permission = new Domain.Entities.Permission
        {
            Name = request.Name,
            Description = request.Description,
            Module = request.Module,
            CanView = request.CanView,
            CanCreate = request.CanCreate,
            CanUpdate = request.CanUpdate,
            CanDelete = request.CanDelete
        };

        await _permissionRepository.AddAsync(permission);
        return MapToDto(permission);
    }

    public async Task<PermissionDto> UpdateAsync(Guid id, UpdatePermissionRequest request)
    {
        var permission = await _permissionRepository.GetByIdAsync(id);
        if (permission == null)
            throw new InvalidOperationException("Permission not found");

        if (request.Name != null)
            permission.Name = request.Name;
        if (request.Description != null)
            permission.Description = request.Description;
        if (request.Module != null)
            permission.Module = request.Module;
        if (request.CanView.HasValue)
            permission.CanView = request.CanView.Value;
        if (request.CanCreate.HasValue)
            permission.CanCreate = request.CanCreate.Value;
        if (request.CanUpdate.HasValue)
            permission.CanUpdate = request.CanUpdate.Value;
        if (request.CanDelete.HasValue)
            permission.CanDelete = request.CanDelete.Value;

        await _permissionRepository.UpdateAsync(permission);
        return MapToDto(permission);
    }

    public async Task DeleteAsync(Guid id)
    {
        await _permissionRepository.DeleteAsync(id);
    }

    private static PermissionDto MapToDto(Domain.Entities.Permission permission)
    {
        return new PermissionDto
        {
            Id = permission.Id,
            Name = permission.Name,
            Description = permission.Description,
            Module = permission.Module,
            CanView = permission.CanView,
            CanCreate = permission.CanCreate,
            CanUpdate = permission.CanUpdate,
            CanDelete = permission.CanDelete,
            CreatedAt = permission.CreatedAt
        };
    }
}