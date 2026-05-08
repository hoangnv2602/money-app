using Api.Src.Application.Admin.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Infrastructure.Services;
using Api.Shared.Application.Common;

namespace Api.Src.Application.Admin.Services;

public interface IAdminService
{
    Task<Result<AdminDto>> CreateAsync(CreateAdminRequest request, CancellationToken ct = default);
    Task<Result<AdminDto>> UpdateAsync(int id, UpdateAdminRequest request, CancellationToken ct = default);
    Task<Result<AdminPagedResult>> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<Result<AdminDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result<AdminDto>> GetByEmailAsync(string email, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
    Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default);
    Task<Result<IEnumerable<string>>> GetPermissionCodesAsync(int adminId, CancellationToken ct = default);
}

public class AdminService : IAdminService
{
    private readonly IAdminRepository _adminRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly IPasswordHasher _passwordHasher;

    public AdminService(
        IAdminRepository adminRepository,
        IRoleRepository roleRepository,
        IPasswordHasher passwordHasher)
    {
        _adminRepository = adminRepository;
        _roleRepository = roleRepository;
        _passwordHasher = passwordHasher;
    }

    public async Task<Result<AdminDto>> CreateAsync(CreateAdminRequest request, CancellationToken ct = default)
    {
        // Check if email already exists
        if (await _adminRepository.EmailExistsAsync(request.Email, ct))
        {
            return Result<AdminDto>.Failure("Email đã được sử dụng", "DUPLICATE_EMAIL");
        }

        var admin = new Api.Src.Domain.Entities.Admin
        {
            Email = request.Email.ToLower().Trim(),
            PasswordHash = _passwordHasher.HashPassword(request.Password),
            FullName = request.FullName.Trim(),
            PhoneNumber = request.PhoneNumber?.Trim(),
            IsEmailVerified = false,
            IsActive = true,
            EmailVerificationToken = Guid.NewGuid().ToString("N"),
            EmailVerificationTokenExpiry = DateTime.UtcNow.AddHours(24),
            CreationTime = DateTime.UtcNow
        };

        await _adminRepository.AddAsync(admin, ct);

        // Assign roles
        if (request.RoleIds.Any())
        {
            await _roleRepository.SetAdminRolesAsync(admin.Id, request.RoleIds, ct);
        }

        var result = await GetAdminDtoAsync(admin.Id, ct);
        return Result<AdminDto>.Success(result);
    }

    public async Task<Result<AdminDto>> UpdateAsync(int id, UpdateAdminRequest request, CancellationToken ct = default)
    {
        var admin = await _adminRepository.GetByIdAsync(id, ct);
        if (admin == null)
        {
            return Result<AdminDto>.Failure("Admin không tìm thấy", "NOT_FOUND");
        }

        if (request.FullName != null)
            admin.FullName = request.FullName.Trim();
        if (request.PhoneNumber != null)
            admin.PhoneNumber = request.PhoneNumber.Trim();
        if (request.IsActive.HasValue)
            admin.IsActive = request.IsActive.Value;

        await _adminRepository.UpdateAsync(admin, ct);

        // Update roles if provided
        if (request.RoleIds != null)
        {
            await _roleRepository.SetAdminRolesAsync(admin.Id, request.RoleIds, ct);
        }

        var result = await GetAdminDtoAsync(admin.Id, ct);
        return Result<AdminDto>.Success(result);
    }

    public async Task<Result<AdminPagedResult>> GetAllAsync(
        int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var (admins, total) = await _adminRepository.GetAllAsync(page, pageSize, search, ct);

        var adminDtos = admins.Select(a => new AdminListDto
        {
            Id = a.Id,
            Email = a.Email,
            FullName = a.FullName,
            AvatarUrl = a.AvatarUrl,
            PhoneNumber = a.PhoneNumber,
            IsEmailVerified = a.IsEmailVerified,
            IsActive = a.IsActive,
            RoleCount = a.AdminRoles.Count,
            CreationTime = a.CreationTime
        });

        return Result<AdminPagedResult>.Success(new AdminPagedResult
        {
            Admins = adminDtos,
            Total = total,
            Page = page,
            PageSize = pageSize
        });
    }

    public async Task<Result<AdminDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var result = await GetAdminDtoAsync(id, ct);
        return Result<AdminDto>.Success(result);
    }

    public async Task<Result<AdminDto>> GetByEmailAsync(string email, CancellationToken ct = default)
    {
        var admin = await _adminRepository.GetByEmailAsync(email, ct);
        if (admin == null)
        {
            return Result<AdminDto>.Failure("Admin không tìm thấy", "NOT_FOUND");
        }

        var result = await GetAdminDtoAsync(admin.Id, ct);
        return Result<AdminDto>.Success(result);
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var admin = await _adminRepository.GetByIdAsync(id, ct);
        if (admin == null)
        {
            return Result.Failure("Admin không tìm thấy", "NOT_FOUND");
        }

        await _adminRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default)
    {
        var admin = await _adminRepository.GetByIdAsync(id, ct);
        if (admin == null)
        {
            return Result.Failure("Admin không tìm thấy", "NOT_FOUND");
        }

        admin.IsActive = isActive;
        await _adminRepository.UpdateAsync(admin, ct);

        return Result.Success();
    }

    public async Task<Result<IEnumerable<string>>> GetPermissionCodesAsync(int adminId, CancellationToken ct = default)
    {
        var codes = await _adminRepository.GetPermissionCodesAsync(adminId, ct);
        return Result<IEnumerable<string>>.Success(codes);
    }

    private async Task<AdminDto> GetAdminDtoAsync(int id, CancellationToken ct)
    {
        var admin = await _adminRepository.GetByIdAsync(id, ct);
        if (admin == null)
        {
            throw new Exception("Admin not found");
        }

        var roles = await _roleRepository.GetByAdminIdAsync(id, ct);

        return new AdminDto
        {
            Id = admin.Id,
            Email = admin.Email,
            FullName = admin.FullName,
            AvatarUrl = admin.AvatarUrl,
            PhoneNumber = admin.PhoneNumber,
            IsEmailVerified = admin.IsEmailVerified,
            IsActive = admin.IsActive,
            CreationTime = admin.CreationTime,
            Roles = roles.Select(r => new RoleDto
            {
                Id = r.Id,
                Name = r.Name,
                Code = r.Code
            })
        };
    }
}