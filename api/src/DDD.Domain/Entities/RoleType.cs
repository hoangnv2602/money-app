namespace DDD.Domain.Entities;

public static class RoleType
{
    /// <summary>Toàn quyền — không cần gán permission, vào được mọi chức năng.</summary>
    public const string All = "All";

    /// <summary>Chỉ có những quyền được gán cho vai trò.</summary>
    public const string Custom = "Custom";
}
