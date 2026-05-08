using Api.Src.Application.Role.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Shared.Application.Common;

namespace Api.Src.Application.Role.Services;

public interface IRoleService
{
    Task<Result<RoleDto>> CreateAsync(CreateRoleRequest request, CancellationToken ct = default);
    Task<Result<RoleDto>> UpdateAsync(int id, UpdateRoleRequest request, CancellationToken ct = default);
    Task<Result<IEnumerable<RoleListDto>>> GetAllAsync(bool? isActive = null, CancellationToken ct = default);
    Task<Result<RoleDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result<RoleDto>> GetByCodeAsync(string code, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
    Task<Result> SetPermissionsAsync(SetRolePermissionsRequest request, CancellationToken ct = default);
    Task<Result> AddPermissionAsync(int roleId, int permissionId, CancellationToken ct = default);
    Task<Result> RemovePermissionAsync(int roleId, int permissionId, CancellationToken ct = default);
    Task<Result<IEnumerable<RoleDto>>> GetByAdminIdAsync(int adminId, CancellationToken ct = default);
}

public class RoleService : IRoleService
{
    private readonly IRoleRepository _roleRepository;
    private readonly IPermissionRepository _permissionRepository;

    public RoleService(IRoleRepository roleRepository, IPermissionRepository permissionRepository)
    {
        _roleRepository = roleRepository;
        _permissionRepository = permissionRepository;
    }

    public async Task<Result<RoleDto>> CreateAsync(CreateRoleRequest request, CancellationToken ct = default)
    {
        // Check if code already exists
        var existing = await _roleRepository.GetByCodeAsync(request.Code, ct);
        if (existing != null)
        {
            return Result<RoleDto>.Failure("Role code đã tồn tại", "DUPLICATE_CODE");
        }

        var role = new Api.Src.Domain.Entities.Role
        {
            Name = request.Name.Trim(),
            Code = request.Code.Trim().ToLower(),
            Description = request.Description?.Trim() ?? "",
            IsDefault = request.IsDefault,
            IsActive = request.IsActive,
            CreationTime = DateTime.UtcNow
        };

        await _roleRepository.AddAsync(role, ct);

        return Result<RoleDto>.Success(MapToDto(role));
    }

    public async Task<Result<RoleDto>> UpdateAsync(int id, UpdateRoleRequest request, CancellationToken ct = default)
    {
        var role = await _roleRepository.GetByIdAsync(id, ct);
        if (role == null)
        {
            return Result<RoleDto>.Failure("Role không tìm thấy", "NOT_FOUND");
        }

        if (request.Name != null)
            role.Name = request.Name.Trim();
        if (request.Description != null)
            role.Description = request.Description.Trim();
        if (request.IsDefault.HasValue)
            role.IsDefault = request.IsDefault.Value;
        if (request.IsActive.HasValue)
            role.IsActive = request.IsActive.Value;

        await _roleRepository.UpdateAsync(role, ct);

        return Result<RoleDto>.Success(MapToDto(role));
    }

    public async Task<Result<IEnumerable<RoleListDto>>> GetAllAsync(bool? isActive = null, CancellationToken ct = default)
    {
        var roles = await _roleRepository.GetAllAsync(isActive, ct);
        return Result<IEnumerable<RoleListDto>>.Success(roles.Select(MapToListDto));
    }

    public async Task<Result<RoleDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var role = await _roleRepository.GetByIdAsync(id, ct);
        if (role == null)
        {
            return Result<RoleDto>.Failure("Role không tìm thấy", "NOT_FOUND");
        }

        return Result<RoleDto>.Success(MapToDto(role));
    }

    public async Task<Result<RoleDto>> GetByCodeAsync(string code, CancellationToken ct = default)
    {
        var role = await _roleRepository.GetByCodeAsync(code, ct);
        if (role == null)
        {
            return Result<RoleDto>.Failure("Role không tìm thấy", "NOT_FOUND");
        }

        return Result<RoleDto>.Success(MapToDto(role));
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var role = await _roleRepository.GetByIdAsync(id, ct);
        if (role == null)
        {
            return Result.Failure("Role không tìm thấy", "NOT_FOUND");
        }

        if (role.IsDefault)
        {
            return Result.Failure("Không thể xóa role mặc định", "CANNOT_DELETE_DEFAULT");
        }

        await _roleRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result> SetPermissionsAsync(SetRolePermissionsRequest request, CancellationToken ct = default)
    {
        var role = await _roleRepository.GetByIdAsync(request.RoleId, ct);
        if (role == null)
        {
            return Result.Failure("Role không tìm thấy", "NOT_FOUND");
        }

        // Clear existing permissions
        foreach (var rp in role.RolePermissions.ToList())
        {
            await _permissionRepository.RemoveRolePermissionAsync(role.Id, rp.PermissionId, ct);
        }

        // Add new permissions
        foreach (var permissionId in request.PermissionIds)
        {
            await _permissionRepository.AddRolePermissionAsync(role.Id, permissionId, ct);
        }

        return Result.Success();
    }

    public async Task<Result> AddPermissionAsync(int roleId, int permissionId, CancellationToken ct = default)
    {
        var role = await _roleRepository.GetByIdAsync(roleId, ct);
        if (role == null)
        {
            return Result.Failure("Role không tìm thấy", "NOT_FOUND");
        }

        await _permissionRepository.AddRolePermissionAsync(roleId, permissionId, ct);
        return Result.Success();
    }

    public async Task<Result> RemovePermissionAsync(int roleId, int permissionId, CancellationToken ct = default)
    {
        await _permissionRepository.RemoveRolePermissionAsync(roleId, permissionId, ct);
        return Result.Success();
    }

    public async Task<Result<IEnumerable<RoleDto>>> GetByAdminIdAsync(int adminId, CancellationToken ct = default)
    {
        var roles = await _roleRepository.GetByAdminIdAsync(adminId, ct);
        return Result<IEnumerable<RoleDto>>.Success(roles.Select(MapToDto));
    }

    private static RoleDto MapToDto(Api.Src.Domain.Entities.Role role)
    {
        return new RoleDto
        {
            Id = role.Id,
            Name = role.Name,
            Code = role.Code,
            Description = role.Description,
            IsDefault = role.IsDefault,
            IsActive = role.IsActive,
            CreationTime = role.CreationTime,
            Permissions = role.RolePermissions.Select(rp => new PermissionDto
            {
                Id = rp.Permission.Id,
                Name = rp.Permission.Name,
                Code = rp.Permission.Code,
                Description = rp.Permission.Description,
                Category = rp.Permission.Category,
                CreationTime = rp.Permission.CreationTime
            })
        };
    }

    private static RoleListDto MapToListDto(Api.Src.Domain.Entities.Role role)
    {
        return new RoleListDto
        {
            Id = role.Id,
            Name = role.Name,
            Code = role.Code,
            Description = role.Description,
            IsDefault = role.IsDefault,
            IsActive = role.IsActive,
            PermissionCount = role.RolePermissions.Count,
            CreationTime = role.CreationTime
        };
    }
}