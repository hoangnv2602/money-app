using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.AdminUsers;
using DDD.Authorization;
using DDD.Common;
using DDD.Exceptions;
using DDD.HttpApi.Host.Filters;
using DDD.Permissions;
using DDD.Roles;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Abstractions;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.AspNetCore.Routing;
using NSubstitute;

namespace DDD.Application.Tests.AdminUsers;

/// <summary>Quản trị viên hạn chế không được tự nâng quyền, và không được vào route chưa khai quyền.</summary>
public class AdminAuthorityTests
{
    private readonly IAdminRepository _admins = Substitute.For<IAdminRepository>();
    private readonly IRoleRepository _roles = Substitute.For<IRoleRepository>();
    private readonly IPermissionRepository _permissionRows = Substitute.For<IPermissionRepository>();
    private readonly ICurrentUser _me = Substitute.For<ICurrentUser>();

    private readonly Role _full = new() { Name = "Full", Type = RoleType.All };
    private readonly Role _limited = RoleWith("admin-users.update", "roles.update");
    private readonly Role _smaller = RoleWith("roles.update");
    private readonly Role _other = RoleWith("customers.delete");

    private static Role RoleWith(params string[] permissions) => new()
    {
        Name = string.Join(",", permissions),
        Permissions = permissions.Select(name => new Permission { Name = name }).ToList()
    };

    private PermissionChecker Checker => new(_me, _admins, _roles);

    private AdminUserService Users => new(_admins, Substitute.For<IPasswordHasher>(), _roles, Checker, _me);

    private RoleService Roles => new(_roles, _permissionRows, new ResourceGuard(
        _me, Substitute.For<DDD.Wallets.IWalletRepository>(), Substitute.For<DDD.WalletShares.IWalletShareRepository>()),
        Checker, _admins, _me);

    private Admin AdminWith(Role role)
    {
        var admin = new Admin { Id = Guid.NewGuid(), Email = $"{Guid.NewGuid()}@test.local", RoleId = role.Id, Role = role };
        _admins.GetByIdAsync(admin.Id).Returns(admin);
        _roles.GetByIdAsync(role.Id).Returns(role);
        return admin;
    }

    private Admin SignIn(Role role)
    {
        foreach (var known in new[] { _full, _limited, _smaller, _other }) _roles.GetByIdAsync(known.Id).Returns(known);
        var admin = AdminWith(role);
        _me.IsAdmin.Returns(true);
        _me.UserId.Returns(admin.Id);
        return admin;
    }

    private static CreateAdminUserRequest NewAdmin(Role role) =>
        new() { Email = "new@test.local", FullName = "New", Password = "secret1", RoleId = role.Id };

    [Fact]
    public async Task A_limited_admin_can_only_hand_out_what_they_hold()
    {
        SignIn(_limited);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Users.CreateAsync(NewAdmin(_full)));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Users.CreateAsync(NewAdmin(_other)));
        await _admins.DidNotReceive().AddAsync(Arg.Any<Admin>());

        await Users.CreateAsync(NewAdmin(_smaller));
        await _admins.Received(1).AddAsync(Arg.Any<Admin>());
    }

    [Fact]
    public async Task A_limited_admin_cannot_take_over_a_stronger_account()
    {
        SignIn(_limited);
        var owner = AdminWith(_full);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => Users.UpdateAsync(owner.Id, new UpdateAdminUserRequest { Password = "secret1" }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Users.DeleteAsync(owner.Id));
    }

    [Fact]
    public async Task Nobody_locks_demotes_or_deletes_themselves()
    {
        var me = SignIn(_full);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => Users.UpdateAsync(me.Id, new UpdateAdminUserRequest { IsActive = false }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => Users.UpdateAsync(me.Id, new UpdateAdminUserRequest { RoleId = _smaller.Id }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Users.DeleteAsync(me.Id));
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => Roles.UpdateAsync(_full.Id, new UpdateRoleRequest { Type = RoleType.Custom }));

        // Form gửi lại cả vai trò và trạng thái cũ.
        await Users.UpdateAsync(me.Id, new UpdateAdminUserRequest { FullName = "Me", RoleId = _full.Id, IsActive = true });
        Assert.Equal("Me", me.FullName);
    }

    [Fact]
    public async Task A_limited_admin_cannot_widen_a_role()
    {
        SignIn(_limited);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => Roles.CreateAsync(new CreateRoleRequest { Name = "X", Type = RoleType.All }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => Roles.UpdateAsync(_smaller.Id, new UpdateRoleRequest { Type = RoleType.All }));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Roles.DeleteAsync(_other.Id));
        await _roles.DidNotReceive().UpdateAsync(Arg.Any<Role>());
    }

    [Fact]
    public async Task A_role_in_use_is_not_deleted()
    {
        SignIn(_full);
        _roles.IsInUseAsync(_other.Id).Returns(true);

        await Assert.ThrowsAsync<InvalidOperationException>(() => Roles.DeleteAsync(_other.Id));
        await _roles.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    private Task Call(params object[] metadata)
    {
        var http = new DefaultHttpContext();
        http.SetEndpoint(new Endpoint(null, new EndpointMetadataCollection(metadata), "test"));
        return new PermissionAuthorizationFilter(Checker, _me).OnAuthorizationAsync(
            new AuthorizationFilterContext(new ActionContext(http, new RouteData(), new ActionDescriptor()), []));
    }

    [Fact]
    public async Task A_route_without_a_declared_permission_needs_full_access()
    {
        SignIn(_limited);
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Call());
        await Call(new AllowAnyAdminAttribute());
        await Call(new AllowAnonymousAttribute());
        await Call(new RequirePermissionAttribute("roles.update"));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Call(new RequirePermissionAttribute("customers.delete")));

        SignIn(_full);
        await Call();
    }

    [Fact]
    public async Task A_locked_admin_loses_access_at_once()
    {
        SignIn(_full).IsActive = false;
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Call());
    }

    [Fact]
    public async Task Customers_are_not_affected()
    {
        _me.IsAdmin.Returns(false);
        _me.CustomerId.Returns(Guid.NewGuid());
        await Call();
    }
}
