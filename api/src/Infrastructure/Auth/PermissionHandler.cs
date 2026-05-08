using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;

namespace Api.Src.Infrastructure.Auth;

public class PermissionRequirement : IAuthorizationRequirement
{
    public string Permission { get; }
    
    public PermissionRequirement(string permission)
    {
        Permission = permission;
    }
}

public class PermissionHandler : AuthorizationHandler<PermissionRequirement>
{
    public PermissionHandler()
    {
    }

    protected override Task HandleRequirementAsync(
        AuthorizationHandlerContext context,
        PermissionRequirement requirement)
    {
        // Check if user has the permission claim
        var permissionClaims = context.User.FindAll("permission");
        
        if (permissionClaims.Any(c => c.Value == requirement.Permission || c.Value == "*"))
        {
            context.Succeed(requirement);
        }
        
        return Task.CompletedTask;
    }
}

public static class AuthorizationPolicies
{
    public const string AdminOnly = "AdminOnly";
    public const string UsersView = "admins.view";
    public const string UsersCreate = "admins.create";
    public const string UsersEdit = "admins.edit";
    public const string UsersDelete = "admins.delete";
    public const string RolesView = "roles.view";
    public const string RolesCreate = "roles.create";
    public const string RolesEdit = "roles.edit";
    public const string RolesDelete = "roles.delete";
    
    public static void AddPermissionPolicies(AuthorizationOptions options)
    {
        // Add default admin policy
        options.AddPolicy(AdminOnly, policy =>
            policy.RequireAuthenticatedUser());
        
        // Add permission-based policies dynamically
        // In practice, you might want to load these from config or database
        options.AddPolicy(UsersView, policy =>
            policy.Requirements.Add(new PermissionRequirement(UsersView)));
        
        options.AddPolicy(UsersCreate, policy =>
            policy.Requirements.Add(new PermissionRequirement(UsersCreate)));
        
        options.AddPolicy(UsersEdit, policy =>
            policy.Requirements.Add(new PermissionRequirement(UsersEdit)));
        
        options.AddPolicy(UsersDelete, policy =>
            policy.Requirements.Add(new PermissionRequirement(UsersDelete)));
    }
}