using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.Common;
using DDD.Exceptions;
using DDD.Permissions;
using DDD.Roles;

namespace DDD.AdminUsers;

public class AdminUserService : IAdminUserService
{
    private readonly IAdminRepository _adminRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly IRoleRepository _roleRepository;
    private readonly IPermissionChecker _permissions;
    private readonly ICurrentUser _currentUser;

    public AdminUserService(
        IAdminRepository adminRepository,
        IPasswordHasher passwordHasher,
        IRoleRepository roleRepository,
        IPermissionChecker permissions,
        ICurrentUser currentUser)
    {
        _adminRepository = adminRepository;
        _passwordHasher = passwordHasher;
        _roleRepository = roleRepository;
        _permissions = permissions;
        _currentUser = currentUser;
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
        EnsurePassword(request.Password);
        await EnsureCanAssignAsync(request.RoleId);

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

        // Đổi email hay mật khẩu của người có quyền cao hơn cũng là một cách chiếm quyền.
        await EnsureCanTouchAsync(admin);

        // Form gửi lại cả những trường không đổi, nên chỉ xét khi giá trị thật sự khác.
        var changesRole = request.RoleId is { } roleId && roleId != admin.RoleId;
        if (id == _currentUser.UserId && (changesRole || request.IsActive == false))
            throw new ForbiddenAccessException("Không tự khoá hay đổi vai trò của chính mình được, hãy nhờ quản trị viên khác.");
        if (changesRole) await EnsureCanAssignAsync(request.RoleId!.Value);
        if (!string.IsNullOrEmpty(request.Password)) EnsurePassword(request.Password);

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

    public async Task DeleteAsync(Guid id)
    {
        if (id == _currentUser.UserId)
            throw new ForbiddenAccessException("Không tự xoá tài khoản của chính mình được.");

        if (await _adminRepository.GetByIdAsync(id) is not { } admin) return;

        await EnsureCanTouchAsync(admin);
        await _adminRepository.DeleteAsync(id);
    }

    private async Task EnsureCanAssignAsync(Guid roleId)
    {
        var role = await _roleRepository.GetByIdAsync(roleId)
            ?? throw new ArgumentException("Không tìm thấy vai trò.");
        await _permissions.EnsureCanManageAsync(role);
    }

    private async Task EnsureCanTouchAsync(Admin admin)
    {
        if (admin.RoleId is { } roleId && await _roleRepository.GetByIdAsync(roleId) is { } role)
            await _permissions.EnsureCanManageAsync(role);
    }

    private static void EnsurePassword(string password)
    {
        if (string.IsNullOrWhiteSpace(password) || password.Length < 6)
            throw new ArgumentException("Mật khẩu phải có ít nhất 6 ký tự.");
    }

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
