using DDD.Auth;
using DDD.Exceptions;
using Microsoft.AspNetCore.Mvc.Filters;

namespace DDD.HttpApi.Host.Filters;

/// <summary>Áp <see cref="FailedLoginLimiter"/> cho mọi action nhận <see cref="LoginRequest"/>.</summary>
public class FailedLoginFilter(FailedLoginLimiter limiter) : IAsyncActionFilter
{
    public async Task OnActionExecutionAsync(ActionExecutingContext context, ActionExecutionDelegate next)
    {
        var login = context.ActionArguments.Values.OfType<LoginRequest>().FirstOrDefault();
        if (login == null)
        {
            await next();
            return;
        }

        var address = context.HttpContext.Connection.RemoteIpAddress;
        limiter.Start(login.Email, address);
        var result = await next();

        // Đúng mật khẩu mà vướng hạn mức thiết bị hay tài khoản bị khoá thì không phải đang dò.
        if (result.Exception is not InvalidCredentialsException) limiter.Succeeded(login.Email, address);
    }
}
