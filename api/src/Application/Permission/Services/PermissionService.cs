using Api.Src.Application.Permission.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Shared.Application.Common;

namespace Api.Src.Application.Permission.Services;

public interface IPermissionService
{
    Task<Result<PermissionDto>> CreateAsync(CreatePermissionRequest request, CancellationToken ct = default);
    Task<Result<PermissionDto>> UpdateAsync(int id, UpdatePermissionRequest request, CancellationToken ct = default);
    Task<Result<IEnumerable<PermissionDto>>> GetAllAsync(CancellationToken ct = default);
    Task<Result<IEnumerable<PermissionGroupDto>>> GetGroupedAsync(CancellationToken ct = default);
    Task<Result<PermissionDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result<IEnumerable<PermissionDto>>> GetByRoleIdAsync(int roleId, CancellationToken ct = default);
    Task<Result<IEnumerable<PermissionDto>>> GetByAdminIdAsync(int adminId, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
    Task<Result> AddToRoleAsync(int roleId, int permissionId, CancellationToken ct = default);
    Task<Result> RemoveFromRoleAsync(int roleId, int permissionId, CancellationToken ct = default);
    Task<Result<IEnumerable<string>>> GetCategoriesAsync(CancellationToken ct = default);
}

public class PermissionService : IPermissionService
{
    private readonly IPermissionRepository _permissionRepository;

    public PermissionService(IPermissionRepository permissionRepository)
    {
        _permissionRepository = permissionRepository;
    }

    public async Task<Result<PermissionDto>> CreateAsync(CreatePermissionRequest request, CancellationToken ct = default)
    {
        // Check if code already exists
        var existing = await _permissionRepository.GetByCodeAsync(request.Code, ct);
        if (existing != null)
        {
            return Result<PermissionDto>.Failure("Permission code đã tồn tại", "DUPLICATE_CODE");
        }

        var permission = new Api.Src.Domain.Entities.Permission
        {
            Name = request.Name.Trim(),
            Code = request.Code.Trim().ToLower(),
            Description = request.Description?.Trim() ?? "",
            Category = request.Category.Trim(),
            CreationTime = DateTime.UtcNow
        };

        await _permissionRepository.AddAsync(permission, ct);

        return Result<PermissionDto>.Success(MapToDto(permission));
    }

    public async Task<Result<PermissionDto>> UpdateAsync(int id, UpdatePermissionRequest request, CancellationToken ct = default)
    {
        var permission = await _permissionRepository.GetByIdAsync(id, ct);
        if (permission == null)
        {
            return Result<PermissionDto>.Failure("Permission không tìm thấy", "NOT_FOUND");
        }

        if (request.Name != null)
            permission.Name = request.Name.Trim();
        if (request.Description != null)
            permission.Description = request.Description.Trim();

        await _permissionRepository.UpdateAsync(permission, ct);

        return Result<PermissionDto>.Success(MapToDto(permission));
    }

    public async Task<Result<IEnumerable<PermissionDto>>> GetAllAsync(CancellationToken ct = default)
    {
        var permissions = await _permissionRepository.GetAllAsync(ct);
        return Result<IEnumerable<PermissionDto>>.Success(permissions.Select(MapToDto));
    }

    public async Task<Result<IEnumerable<PermissionGroupDto>>> GetGroupedAsync(CancellationToken ct = default)
    {
        var permissions = await _permissionRepository.GetAllAsync(ct);
        
        var grouped = permissions
            .GroupBy(p => p.Category)
            .Select(g => new PermissionGroupDto
            {
                Category = g.Key,
                Permissions = g.Select(MapToDto)
            });

        return Result<IEnumerable<PermissionGroupDto>>.Success(grouped);
    }

    public async Task<Result<PermissionDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var permission = await _permissionRepository.GetByIdAsync(id, ct);
        if (permission == null)
        {
            return Result<PermissionDto>.Failure("Permission không tìm thấy", "NOT_FOUND");
        }

        return Result<PermissionDto>.Success(MapToDto(permission));
    }

    public async Task<Result<IEnumerable<PermissionDto>>> GetByRoleIdAsync(int roleId, CancellationToken ct = default)
    {
        var permissions = await _permissionRepository.GetByRoleIdAsync(roleId, ct);
        return Result<IEnumerable<PermissionDto>>.Success(permissions.Select(MapToDto));
    }

    public async Task<Result<IEnumerable<PermissionDto>>> GetByAdminIdAsync(int adminId, CancellationToken ct = default)
    {
        var permissions = await _permissionRepository.GetByAdminIdAsync(adminId, ct);
        return Result<IEnumerable<PermissionDto>>.Success(permissions.Select(MapToDto));
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var permission = await _permissionRepository.GetByIdAsync(id, ct);
        if (permission == null)
        {
            return Result.Failure("Permission không tìm thấy", "NOT_FOUND");
        }

        await _permissionRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result> AddToRoleAsync(int roleId, int permissionId, CancellationToken ct = default)
    {
        await _permissionRepository.AddRolePermissionAsync(roleId, permissionId, ct);
        return Result.Success();
    }

    public async Task<Result> RemoveFromRoleAsync(int roleId, int permissionId, CancellationToken ct = default)
    {
        await _permissionRepository.RemoveRolePermissionAsync(roleId, permissionId, ct);
        return Result.Success();
    }

    public async Task<Result<IEnumerable<string>>> GetCategoriesAsync(CancellationToken ct = default)
    {
        var categories = await _permissionRepository.GetCategoriesAsync(ct);
        return Result<IEnumerable<string>>.Success(categories);
    }

    private static PermissionDto MapToDto(Api.Src.Domain.Entities.Permission permission)
    {
        return new PermissionDto
        {
            Id = permission.Id,
            Name = permission.Name,
            Code = permission.Code,
            Description = permission.Description,
            Category = permission.Category,
            CreationTime = permission.CreationTime
        };
    }
}