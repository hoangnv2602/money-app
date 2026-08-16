using DDD.Domain.Authorization;
using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Seeders;

/// <summary>
/// Đồng bộ bảng Permissions theo <see cref="PermissionDefinitions"/>.
/// Chạy lại được nhiều lần (idempotent): thêm quyền mới, cập nhật tên hiển thị/nhóm
/// đã đổi, gỡ quyền không còn khai trong code.
/// </summary>
public class PermissionSeeder
{
    private readonly AppDbContext _context;

    public PermissionSeeder(AppDbContext context)
    {
        _context = context;
    }

    public async Task<PermissionSeedResult> SeedAsync(CancellationToken cancellationToken = default)
    {
        var definitions = PermissionDefinitions.All;
        var definedNames = definitions.Select(d => d.Name).ToHashSet();

        var existing = await _context.Permissions
            .Include(p => p.Roles)
            .ToListAsync(cancellationToken);
        var existingByName = existing.ToDictionary(p => p.Name);

        var result = new PermissionSeedResult();
        var now = DateTime.UtcNow;

        foreach (var definition in definitions)
        {
            if (existingByName.TryGetValue(definition.Name, out var permission))
            {
                if (permission.DisplayName == definition.DisplayName && permission.Module == definition.Module)
                    continue;

                permission.DisplayName = definition.DisplayName;
                permission.Module = definition.Module;
                permission.UpdatedAt = now;
                result.Updated.Add(definition.Name);
            }
            else
            {
                _context.Permissions.Add(new Permission
                {
                    Name = definition.Name,
                    DisplayName = definition.DisplayName,
                    Module = definition.Module,
                    CreatedAt = now
                });
                result.Added.Add(definition.Name);
            }
        }

        // Quyền không còn trong code thì bỏ đi, kèm mọi liên kết tới role.
        var obsolete = existing.Where(p => !definedNames.Contains(p.Name)).ToList();
        foreach (var permission in obsolete)
        {
            permission.Roles.Clear();
            _context.Permissions.Remove(permission);
            result.Removed.Add(permission.Name);
        }

        await _context.SaveChangesAsync(cancellationToken);
        return result;
    }
}

public class PermissionSeedResult
{
    public List<string> Added { get; } = [];
    public List<string> Updated { get; } = [];
    public List<string> Removed { get; } = [];

    public bool HasChanges => Added.Count > 0 || Updated.Count > 0 || Removed.Count > 0;
}
