using Api.Src.Application.Auth.DTOs;
using Api.Src.Application.Auth.Services;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/[controller]")]
public class CustomersAuthController : ControllerBase
{
    private readonly ICustomerAuthService _customerAuthService;

    public CustomersAuthController(ICustomerAuthService customerAuthService)
    {
        _customerAuthService = customerAuthService;
    }

    /// <summary>
    /// Register new customer (mobile app user)
    /// </summary>
    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _customerAuthService.RegisterAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<AuthResponse>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Login for customers (mobile app)
    /// </summary>
    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _customerAuthService.LoginAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<AuthResponse>.Ok(result.Value))
            : Unauthorized(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Refresh token
    /// </summary>
    [HttpPost("refresh-token")]
    public async Task<IActionResult> RefreshToken([FromBody] RefreshTokenRequest request, CancellationToken ct)
    {
        var result = await _customerAuthService.RefreshTokenAsync(request.RefreshToken, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<TokenResponse>.Ok(result.Value))
            : Unauthorized(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Verify email with token
    /// </summary>
    [HttpPost("verify-email")]
    public async Task<IActionResult> VerifyEmail([FromBody] VerifyEmailRequest request, CancellationToken ct)
    {
        var result = await _customerAuthService.VerifyEmailAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<MessageResponse>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Logout
    /// </summary>
    [HttpPost("logout")]
    public async Task<IActionResult> Logout(CancellationToken ct)
    {
        // Get customer ID from JWT token claims
        var customerIdClaim = User.FindFirst("sub");
        if (customerIdClaim == null || !int.TryParse(customerIdClaim.Value, out var customerId))
        {
            return Unauthorized(ApiResponse.Fail("Unauthorized", "UNAUTHORIZED"));
        }

        var result = await _customerAuthService.LogoutAsync(customerId, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<MessageResponse>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}