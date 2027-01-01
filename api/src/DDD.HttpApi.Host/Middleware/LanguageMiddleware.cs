using DDD.Localization;

namespace DDD.HttpApi.Host.Middleware;

/// <summary>Đặt ngôn ngữ cho cả request. Phải đứng ngoài middleware bắt lỗi, không thì câu báo lỗi luôn là tiếng Việt.</summary>
public class LanguageMiddleware(RequestDelegate next)
{
    public async Task InvokeAsync(HttpContext context)
    {
        using var _ = Lang.Use(Lang.Parse(context.Request.Headers.AcceptLanguage.ToString()));
        await next(context);
    }
}
