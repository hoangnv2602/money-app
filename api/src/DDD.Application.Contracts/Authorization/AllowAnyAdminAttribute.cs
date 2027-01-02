namespace DDD.Authorization;

/// <summary>
/// Cho mọi quản trị viên gọi, bất kể vai trò: việc của chính họ (hồ sơ, mật khẩu, đăng xuất) hoặc dữ liệu ai cũng xem được.
/// Endpoint không có attribute này lẫn <see cref="RequirePermissionAttribute"/> thì chỉ quản trị viên toàn quyền mới gọi được.
/// </summary>
[AttributeUsage(AttributeTargets.Method)]
public class AllowAnyAdminAttribute : Attribute
{
}
