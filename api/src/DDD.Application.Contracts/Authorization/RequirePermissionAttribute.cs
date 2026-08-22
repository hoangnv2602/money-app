using DDD.Permissions;
using DDD.Roles;

namespace DDD.Authorization;

/// <summary>
/// Đánh dấu controller/action cần quyền cụ thể. Key phải trùng một mục trong
/// <c>PermissionDefinitions.All</c>. Role loại <c>All</c> bỏ qua mọi kiểm tra.
///
///   [RequirePermission(PermissionDefinitions.Customers.Create)]
///   public Task&lt;...&gt; Create(...) { }
///
/// Dùng hằng số trong <c>PermissionDefinitions</c> để compiler bắt được khi đổi tên quyền.
/// </summary>
[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = true)]
public class RequirePermissionAttribute : Attribute
{
    /// <summary>Key duy nhất, ví dụ "customers.create".</summary>
    public string Permission { get; }

    public RequirePermissionAttribute(string permission)
    {
        if (string.IsNullOrWhiteSpace(permission))
            throw new ArgumentException("Permission key is required.", nameof(permission));

        Permission = permission;
    }
}
