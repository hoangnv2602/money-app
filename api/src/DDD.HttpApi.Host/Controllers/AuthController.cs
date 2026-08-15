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

    /// <summary>
    /// Gửi email kèm link đặt lại mật khẩu. Luôn trả 200 kể cả khi email không tồn tại,
    /// để không lộ danh sách tài khoản đã đăng ký.
    /// </summary>
    [HttpPost("forgot-password")]
    public async Task<IActionResult> ForgotPassword([FromBody] ForgotPasswordRequest request)
    {
        await _authService.ForgotPasswordAsync(request.Email);
        return Ok(new { message = "Nếu email tồn tại, hướng dẫn đặt lại mật khẩu đã được gửi." });
    }

    /// <summary>Đặt mật khẩu mới bằng token nhận qua email.</summary>
    [HttpPost("reset-password")]
    public async Task<IActionResult> ResetPassword([FromBody] ResetPasswordRequest request)
    {
        await _authService.ResetPasswordAsync(request.Token, request.NewPassword);
        return Ok(new { message = "Đặt lại mật khẩu thành công." });
    }

    [HttpPost("refresh")]
    public async Task<ActionResult<LoginResponse>> RefreshToken([FromBody] RefreshTokenRequest request)
    {
        var response = await _authService.RefreshTokenAsync(request.RefreshToken);
        return Ok(response);
    }
}