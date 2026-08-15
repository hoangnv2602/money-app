using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Contracts.Abstractions.Infrastructure;
using AdminEntity = DDD.Domain.Entities.Admin;

namespace DDD.Application.AdminUser;

public class AdminUserService : IAdminUserService
{
    private readonly IAdminRepository _adminRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly IPasswordHasher _passwordHasher;

    public AdminUserService(
        IAdminRepository adminRepository,
        IRoleRepository roleRepository,
        IPasswordHasher passwordHasher)
    {
        _adminRepository = adminRepository;
        _roleRepository = roleRepository;
        _passwordHasher = passwordHasher;
    }

    public async Task<PaginatedResult<AdminEntity>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null)
    {
        return await _adminRepository.GetAllAsync(page, pageSize, search, status);
    }

    public async Task<AdminEntity?> GetByIdAsync(Guid id)
    {
        return await _adminRepository.GetByIdAsync(id);
    }

    public async Task<AdminEntity> CreateAsync(CreateAdminUserDto dto)
    {
        // Check if email already exists
        var existing = await _adminRepository.GetByEmailAsync(dto.Email);
        if (existing != null)
            throw new Exception("Email already exists");

        var admin = new AdminEntity
        {
            Id = Guid.NewGuid(),
            Email = dto.Email,
            PasswordHash = _passwordHasher.Hash(dto.Password),
            FullName = dto.FullName,
            PhoneNumber = dto.PhoneNumber,
            RoleId = dto.RoleId,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _adminRepository.AddAsync(admin);
        return admin;
    }

    public async Task<AdminEntity> UpdateAsync(Guid id, UpdateAdminUserDto dto)
    {
        var admin = await _adminRepository.GetByIdAsync(id);
        if (admin == null)
            throw new Exception("Admin user not found");

        if (dto.Email != null && dto.Email != admin.Email)
        {
            var existing = await _adminRepository.GetByEmailAsync(dto.Email);
            if (existing != null && existing.Id != id)
                throw new Exception("Email already exists");
            admin.Email = dto.Email;
        }

        if (dto.FullName != null)
            admin.FullName = dto.FullName;
        if (dto.PhoneNumber != null)
            admin.PhoneNumber = dto.PhoneNumber;
        if (dto.RoleId.HasValue)
            admin.RoleId = dto.RoleId.Value;
        if (dto.IsActive.HasValue)
            admin.IsActive = dto.IsActive.Value;
        if (dto.Password != null && !string.IsNullOrEmpty(dto.Password))
            admin.PasswordHash = _passwordHasher.Hash(dto.Password);

        admin.UpdatedAt = DateTime.UtcNow;
        await _adminRepository.UpdateAsync(admin);
        return admin;
    }

    public async Task DeleteAsync(Guid id)
    {
        await _adminRepository.DeleteAsync(id);
    }
}

public class CreateAdminUserDto
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
    public Guid RoleId { get; set; }
}

public class UpdateAdminUserDto
{
    public string? Email { get; set; }
    public string? Password { get; set; }
    public string? FullName { get; set; }
    public string? PhoneNumber { get; set; }
    public Guid? RoleId { get; set; }
    public bool? IsActive { get; set; }
}
