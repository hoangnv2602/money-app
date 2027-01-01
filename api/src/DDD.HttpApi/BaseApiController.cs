using DDD.Abstractions;
using DDD.Exceptions;
using DDD.Localization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

namespace DDD.HttpApi;

/// <summary>
/// Base for API controllers. Exposes the caller identity taken from the JWT so that
/// endpoints never have to trust a customer id supplied in the URL or body.
/// </summary>
[ApiController]
public abstract class BaseApiController : ControllerBase
{
    private ICurrentUser? _currentUser;

    protected ICurrentUser CurrentUser =>
        _currentUser ??= HttpContext.RequestServices.GetRequiredService<ICurrentUser>();

    /// <summary>Customer id of the caller; throws 403 for admin tokens.</summary>
    protected Guid CurrentCustomerId =>
        CurrentUser.CustomerId
        ?? throw new ForbiddenAccessException(Lang.Pick(
            "Chức năng này chỉ dành cho tài khoản người dùng.",
            "This feature is only for customer accounts."));
}
