using DDD.Localization;
using DDD.Abstractions;
using DDD.Authorization;
using DDD.Common;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Permissions;
using DDD.Roles;
using Microsoft.AspNetCore.Mvc.Filters;

namespace DDD.HttpApi.Host.Filters;

/// <summary>
/// Reads <see cref="RequirePermissionAttribute"/> on the endpoint and rejects requests
/// whose admin token lacks the required permission. Customer tokens bypass this filter
/// because they are not allowed on the web admin surface at all — that gate is enforced
/// by requiring the caller to be an admin via <see cref="ICurrentUser.IsAdmin"/>.
///
/// Role loại <c>All</c> thì <see cref="IPermissionChecker"/> luôn trả về true, nên filter
/// không cần biết về <see cref="Role"/>.
/// </summary>
public class PermissionAuthorizationFilter : IAsyncAuthorizationFilter
{
    private readonly IPermissionChecker _permissionChecker;
    private readonly ICurrentUser _currentUser;

    public PermissionAuthorizationFilter(IPermissionChecker permissionChecker, ICurrentUser currentUser)
    {
        _permissionChecker = permissionChecker;
        _currentUser = currentUser;
    }

    public async Task OnAuthorizationAsync(AuthorizationFilterContext context)
    {
        // Endpoint chưa có metadata thì bỏ qua (ví dụ endpoint anonymous).
        var endpoint = context.HttpContext.GetEndpoint();
        if (endpoint == null)
            return;

        var required = endpoint.Metadata
            .GetMetadata<RequirePermissionAttribute>();
        if (required == null)
            return;

        // Filter này chỉ dành cho admin. Customer token không có CustomerId claim
        // nên IsAdmin == false; ném Forbidden để middleware ánh xạ sang 403.
        if (!_currentUser.IsAdmin)
        {
            // Endpoint dùng chung cho cả app mobile: quyền không áp dụng cho customer,
            // việc chặn dữ liệu của người khác do ResourceGuard trong service lo.
            if (endpoint.Metadata.GetMetadata<AllowCustomerAttribute>() != null
                && _currentUser.CustomerId.HasValue)
            {
                return;
            }

            throw new ForbiddenAccessException(
                "This endpoint requires an admin account.");
        }

        var allowed = await _permissionChecker.HasPermissionAsync(required.Permission);
        if (!allowed)
        {
            throw new ForbiddenAccessException(Lang.Pick(
                $"Bạn không có quyền làm việc này ({required.Permission}).",
                $"You don't have permission to do this ({required.Permission})."));
        }
    }
}
