using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Auth;
using DDD.Application.Contracts.Auth;

namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/auth")]
[AllowAnonymous]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;

    public AuthController(IAuthService authService)
    {
        _authService = authService;
    }

    [HttpPost("login")]
    public async Task<ActionResult<LoginResponse>> Login([FromBody] LoginRequest request)
    {
        var response = await _authService.LoginAsync(request.Email, request.Password);
        return Ok(response);
    }

    /// <summary>
    /// Register a new customer account (for mobile app)
    /// </summary>
    [HttpPost("register")]
    public async Task<ActionResult<LoginResponse>> Register([FromBody] RegisterRequest request)
    {
        var response = await _authService.RegisterAsync(
            request.Email, 
            request.Password, 
            request.FullName, 
            request.PhoneNumber);
        return Ok(response);
    }

    /// <summary>
    /// Register a new admin account (for webadmin).
    /// Anonymous only while no admin exists yet (first-run bootstrap); afterwards an
    /// authenticated admin must create further admin accounts.
    /// </summary>
    [HttpPost("admin/register")]
    public async Task<ActionResult<LoginResponse>> AdminRegister([FromBody] AdminRegisterRequest request)
    {
        var response = await _authService.AdminRegisterAsync(
            request.Email,
            request.Password,
            request.FullName,
            request.PhoneNumber,
            request.RoleId);
        return Ok(response);
    }

    [HttpPost("refresh")]
    public async Task<ActionResult<LoginResponse>> RefreshToken([FromBody] RefreshTokenRequest request)
    {
        var response = await _authService.RefreshTokenAsync(request.RefreshToken);
        return Ok(response);
    }
}