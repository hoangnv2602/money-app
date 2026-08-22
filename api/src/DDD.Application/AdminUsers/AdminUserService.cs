using DDD.Abstractions.Infrastructure;
using DDD.Common;
using DDD.Roles;

namespace DDD.AdminUsers;

public class AdminUserService : IAdminUserService
{
    private readonly IAdminRepository _adminRepository;
    private readonly IPasswordHasher _passwordHasher;

    public AdminUserService(IAdminRepository adminRepository, IPasswordHasher passwordHasher)
    {
        _adminRepository = adminRepository;
        _passwordHasher = passwordHasher;
    }

    public async Task<PagedResult<AdminUserDto>> GetAllAsync(
        int page = 1,
        int pageSize = 10,
        string? search = null,
        string? status = null)
    {
        var result = await _adminRepository.GetAllAsync(page, pageSize, search, status);

        return new PagedResult<AdminUserDto>(
            result.Items.Select(MapToDto).ToList(),
            result.Page,
            result.PageSize,
            result.Total);
    }

    public async Task<AdminUserDto?> GetByIdAsync(Guid id)
    {
        var admin = await _adminRepository.GetByIdAsync(id);
        return admin is null ? null : MapToDto(admin);
    }

    public async Task<AdminUserDto> CreateAsync(CreateAdminUserRequest request)
    {
        if (await _adminRepository.GetByEmailAsync(request.Email) != null)
            throw new ArgumentException("Email này đã được sử dụng.");

        var admin = new Admin
        {
            Id = Guid.NewGuid(),
            Email = request.Email,
            PasswordHash = _passwordHasher.Hash(request.Password),
            FullName = request.FullName,
            PhoneNumber = request.PhoneNumber,
            RoleId = request.RoleId,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _adminRepository.AddAsync(admin);
        return MapToDto(admin);
    }

    public async Task<AdminUserDto> UpdateAsync(Guid id, UpdateAdminUserRequest request)
    {
        var admin = await _adminRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Không tìm thấy tài khoản quản trị.");

        if (request.Email != null && request.Email != admin.Email)
        {
            var existing = await _adminRepository.GetByEmailAsync(request.Email);
            if (existing != null && existing.Id != id)
                throw new ArgumentException("Email này đã được sử dụng.");
            admin.Email = request.Email;
        }

        if (request.FullName != null)
            admin.FullName = request.FullName;
        if (request.PhoneNumber != null)
            admin.PhoneNumber = request.PhoneNumber;
        if (request.RoleId.HasValue)
            admin.RoleId = request.RoleId.Value;
        if (request.IsActive.HasValue)
            admin.IsActive = request.IsActive.Value;

        // Chuỗi rỗng nghĩa là "không đổi", không phải "đặt mật khẩu rỗng":
        // form bên admin luôn gửi field password kể cả khi người dùng không nhập gì.
        if (!string.IsNullOrEmpty(request.Password))
            admin.PasswordHash = _passwordHasher.Hash(request.Password);

        admin.UpdatedAt = DateTime.UtcNow;
        await _adminRepository.UpdateAsync(admin);
        return MapToDto(admin);
    }

    public Task DeleteAsync(Guid id) => _adminRepository.DeleteAsync(id);

    private static AdminUserDto MapToDto(Admin admin) => new()
    {
        Id = admin.Id,
        Email = admin.Email,
        FullName = admin.FullName,
        PhoneNumber = admin.PhoneNumber,
        RoleId = admin.RoleId,
        RoleName = admin.Role?.Name,
        IsActive = admin.IsActive,
        LastLoginAt = admin.LastLoginAt,
        CreatedAt = admin.CreatedAt,
        UpdatedAt = admin.UpdatedAt
    };
}
