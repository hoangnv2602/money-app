using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Exceptions;
using Microsoft.AspNetCore.Mvc;

namespace DDD.HttpApi.Host.Controllers;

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
        ?? throw new ForbiddenAccessException("This endpoint is only available to customer accounts.");
}
