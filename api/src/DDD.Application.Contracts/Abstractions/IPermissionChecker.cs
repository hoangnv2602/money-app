namespace DDD.Abstractions;

/// <summary>
/// Kiểm tra người đang đăng nhập có quyền nào đó không.
/// Vai trò loại All đi qua mọi kiểm tra mà không cần gán permission.
/// </summary>
public interface IPermissionChecker
{
    Task<bool> HasPermissionAsync(string permission, CancellationToken cancellationToken = default);

    /// <summary>Người gọi là quản trị viên đang hoạt động và có vai trò toàn quyền.</summary>
    Task<bool> HasFullAccessAsync();

    /// <summary>
    /// Chặn việc tự nâng quyền: chỉ được tạo, sửa, xoá hay gán vai trò không vượt quá quyền của chính mình.
    /// </summary>
    /// <exception cref="DDD.Exceptions.ForbiddenAccessException">Vai trò có quyền mà người gọi không có.</exception>
    Task EnsureCanManageAsync(bool isAllAccess, IEnumerable<string> permissions);
}
