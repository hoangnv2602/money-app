using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace Api.Src.Infrastructure.Auth;

/// <summary>
/// Global authorization filter that checks for RequirePermission attributes
/// </summary>
public class PermissionAuthorizationFilter : IAuthorizationFilter
{
    public void OnAuthorization(AuthorizationFilterContext context)
    {
        // Skip for non-authenticated endpoints (like auth controller login/register)
        var endpoint = context.HttpContext.GetEndpoint();
        if (endpoint?.Metadata?.GetMetadata<Microsoft.AspNetCore.Mvc.Controllers.ControllerActionDescriptor>() == null)
            return;
        
        // Get the action method to check for RequirePermission attributes
        var actionDescriptor = endpoint.Metadata.GetMetadata<Microsoft.AspNetCore.Mvc.Controllers.ControllerActionDescriptor>();
        if (actionDescriptor == null) return;
        
        // Check method-level attributes first
        var methodPermission = actionDescriptor.MethodInfo
            .GetCustomAttributes(true)
            .OfType<RequirePermissionAttribute>()
            .FirstOrDefault();
            
        var methodAnyPermission = actionDescriptor.MethodInfo
            .GetCustomAttributes(true)
            .OfType<RequireAnyPermissionAttribute>()
            .FirstOrDefault();
            
        var methodAllPermission = actionDescriptor.MethodInfo
            .GetCustomAttributes(true)
            .OfType<RequireAllPermissionsAttribute>()
            .FirstOrDefault();
            
        // Then check class-level attributes
        var classPermission = actionDescriptor.ControllerTypeInfo
            .GetCustomAttributes(true)
            .OfType<RequirePermissionAttribute>()
            .FirstOrDefault();
            
        var classAnyPermission = actionDescriptor.ControllerTypeInfo
            .GetCustomAttributes(true)
            .OfType<RequireAnyPermissionAttribute>()
            .FirstOrDefault();
            
        var classAllPermission = actionDescriptor.ControllerTypeInfo
            .GetCustomAttributes(true)
            .OfType<RequireAllPermissionsAttribute>()
            .FirstOrDefault();
        
        // Determine which permission check to apply (method takes precedence)
        var permissionAttr = methodPermission ?? classPermission;
        var anyPermissionAttr = methodAnyPermission ?? classAnyPermission;
        var allPermissionAttr = methodAllPermission ?? classAllPermission;
        
        // If no permission attributes, allow (default authorization will handle)
        if (permissionAttr == null && anyPermissionAttr == null && allPermissionAttr == null)
            return;
        
        // Check authentication first
        if (context.HttpContext.User?.Identity?.IsAuthenticated != true)
        {
            context.Result = new UnauthorizedResult();
            return;
        }
        
        // Get all permission claims from user
        var permissionClaims = context.HttpContext.User.FindAll("permission")
            .Select(c => c.Value)
            .ToHashSet();
        
        // Check if user has wildcard permission
        var hasWildcardPermission = permissionClaims.Contains("*");
        
        // Check RequirePermission
        if (permissionAttr != null)
        {
            if (!hasWildcardPermission && !permissionClaims.Contains(permissionAttr.Permission))
            {
                context.Result = new ForbidResult();
                return;
            }
        }
        
        // Check RequireAnyPermission
        if (anyPermissionAttr != null)
        {
            if (!hasWildcardPermission && !anyPermissionAttr.Permissions.Any(p => permissionClaims.Contains(p)))
            {
                context.Result = new ForbidResult();
                return;
            }
        }
        
        // Check RequireAllPermissions
        if (allPermissionAttr != null)
        {
            if (!hasWildcardPermission && !allPermissionAttr.Permissions.All(p => permissionClaims.Contains(p)))
            {
                context.Result = new ForbidResult();
                return;
            }
        }
    }
}