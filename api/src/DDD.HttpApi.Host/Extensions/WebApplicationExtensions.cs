using DDD.HttpApi.Host.Middleware;

namespace DDD.HttpApi.Host.Extensions;

public static class WebApplicationExtensions
{
    public static WebApplication UsePresentation(this WebApplication app)
    {
        app.UseMiddleware<LanguageMiddleware>();

        // Global Exception Handler
        app.UseMiddleware<ExceptionHandlingMiddleware>();

        // HTTPS Redirection
        app.UseHttpsRedirection();

        // Security headers — keep them before CORS so they ship on preflight too
        app.Use(async (context, next) =>
        {
            context.Response.Headers["Referrer-Policy"] = "strict-origin-when-cross-origin";
            await next();
        });

        // CORS
        app.UseCors();

        // Authentication & Authorization
        app.UseAuthentication();
        app.UseAuthorization();

        // Map Controllers
        app.MapControllers();

        // Health Check Endpoint — must stay reachable without a token for probes
        app.MapGet("/health", () => Results.Ok(new
        {
            Status = "Healthy",
            Timestamp = DateTime.UtcNow,
            Version = "1.0.0"
        })).AllowAnonymous();

        return app;
    }
}
