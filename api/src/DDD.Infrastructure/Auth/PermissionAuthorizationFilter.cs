// Stub file - actual authorization should be done via JWT middleware in HttpApi.Host
namespace DDD.Infrastructure.Auth;

[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = true)]
public class RequirePermissionAttribute : Attribute
{
    public string Module { get; }
    public string Action { get; }

    public RequirePermissionAttribute(string module, string action)
    {
        Module = module;
        Action = action;
    }
}