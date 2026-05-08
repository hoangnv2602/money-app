using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace Api.Src.Infrastructure.Auth;

/// <summary>
/// Attribute to require specific permission for an endpoint
/// Usage: [RequirePermission("users.view")]
/// </summary>
[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method)]
public class RequirePermissionAttribute : Attribute, IAuthorizationFilter
{
    public string Permission { get; }
    
    public RequirePermissionAttribute(string permission)
    {
        Permission = permission;
    }
    
    public void OnAuthorization(AuthorizationFilterContext context)
    {
        // Check if user is authenticated
        if (!context.HttpContext.User.Identity?.IsAuthenticated ?? true)
        {
            context.Result = new UnauthorizedResult();
            return;
        }
        
        // Check permission claims
        var permissionClaims = context.HttpContext.User.FindAll("permission");
        var hasPermission = permissionClaims.Any(c => 
            c.Value == Permission || 
            c.Value == "*");
        
        if (!hasPermission)
        {
            context.Result = new ForbidResult();
        }
    }
}

/// <summary>
/// Attribute to require any of the specified permissions
/// Usage: [RequireAnyPermission("users.view", "users.edit")]
/// </summary>
[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method)]
public class RequireAnyPermissionAttribute : Attribute, IAuthorizationFilter
{
    public string[] Permissions { get; }
    
    public RequireAnyPermissionAttribute(params string[] permissions)
    {
        Permissions = permissions;
    }
    
    public void OnAuthorization(AuthorizationFilterContext context)
    {
        if (!context.HttpContext.User.Identity?.IsAuthenticated ?? true)
        {
            context.Result = new UnauthorizedResult();
            return;
        }
        
        var permissionClaims = context.HttpContext.User.FindAll("permission");
        var hasAnyPermission = Permissions.Any(p => 
            permissionClaims.Any(c => c.Value == p || c.Value == "*"));
        
        if (!hasAnyPermission)
        {
            context.Result = new ForbidResult();
        }
    }
}

/// <summary>
/// Attribute to require all of the specified permissions
/// Usage: [RequireAllPermissions("users.view", "users.edit")]
/// </summary>
[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method)]
public class RequireAllPermissionsAttribute : Attribute, IAuthorizationFilter
{
    public string[] Permissions { get; }
    
    public RequireAllPermissionsAttribute(params string[] permissions)
    {
        Permissions = permissions;
    }
    
    public void OnAuthorization(AuthorizationFilterContext context)
    {
        if (!context.HttpContext.User.Identity?.IsAuthenticated ?? true)
        {
            context.Result = new UnauthorizedResult();
            return;
        }
        
        var permissionClaims = context.HttpContext.User.FindAll("permission").Select(c => c.Value).ToHashSet();
        
        var hasAllPermissions = Permissions.All(p => 
            permissionClaims.Contains(p) || permissionClaims.Contains("*"));
        
        if (!hasAllPermissions)
        {
            context.Result = new ForbidResult();
        }
    }
}