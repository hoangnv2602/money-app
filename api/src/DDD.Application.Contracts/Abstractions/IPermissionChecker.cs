namespace DDD.Application.Contracts.Abstractions;

/// <summary>
/// Kiểm tra người đang đăng nhập có quyền nào đó không.
/// Vai trò loại All đi qua mọi kiểm tra mà không cần gán permission.
/// </summary>
public interface IPermissionChecker
{
    Task<bool> HasPermissionAsync(string permission, CancellationToken cancellationToken = default);
}
