using DDD.Customers;
using DDD.Localization;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Auth;

[ApiController]
[Route("api/auth")]
// Cố ý không đặt [AllowAnonymous] ở cấp class: attribute đó thắng mọi [Authorize] ở
// cấp action, nên /me và /logout sẽ lọt qua tầng xác thực. Khai báo rõ từng endpoint.
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;
    private readonly IEmailVerificationService _emailVerificationService;

    public AuthController(IAuthService authService, IEmailVerificationService emailVerificationService)
    {
        _authService = authService;
        _emailVerificationService = emailVerificationService;
    }

    [HttpPost("login")]
    [AllowAnonymous]
    public async Task<ActionResult<LoginResponse>> Login([FromBody] LoginRequest request)
    {
        var response = await _authService.LoginAsync(request);
        return Ok(response);
    }

    /// <summary>Đăng nhập/đăng ký bằng Google — email chưa từng thấy thì tự tạo tài khoản mới.</summary>
    [HttpPost("google")]
    [AllowAnonymous]
    public async Task<ActionResult<LoginResponse>> GoogleLogin([FromBody] GoogleLoginRequest request)
    {
        var response = await _authService.GoogleLoginAsync(request);
        return Ok(response);
    }

    /// <summary>Bước một của đăng ký: gửi mã 6 số tới email, chưa tạo tài khoản.</summary>
    [HttpPost("register/code")]
    [AllowAnonymous]
    public async Task<ActionResult<EmailVerificationSentDto>> SendRegistrationCode(
        [FromBody] SendRegistrationCodeRequest request)
    {
        return Ok(await _authService.SendRegistrationCodeAsync(request));
    }

    /// <summary>
    /// Register a new customer account (for mobile app). Cần mã từ <c>register/code</c>.
    /// </summary>
    [HttpPost("register")]
    [AllowAnonymous]
    public async Task<ActionResult<LoginResponse>> Register([FromBody] RegisterRequest request)
    {
        var response = await _authService.RegisterAsync(request);
        return Ok(response);
    }

    /// <summary>
    /// Register a new admin account (for webadmin).
    /// Anonymous only while no admin exists yet (first-run bootstrap); afterwards an
    /// authenticated admin must create further admin accounts.
    /// </summary>
    [HttpPost("admin/register")]
    [AllowAnonymous]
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
    /// <summary>
    /// Đổi mật khẩu khi đang đăng nhập. Đổi xong mọi phiên cũ bị thu hồi, kể cả phiên
    /// đang gọi — client phải đăng nhập lại.
    /// </summary>
    [HttpPost("change-password")]
    [Authorize]
    public async Task<IActionResult> ChangePassword([FromBody] ChangePasswordRequest request)
    {
        await _authService.ChangePasswordAsync(request.CurrentPassword, request.NewPassword, request.LogoutAllDevices);
        return NoContent();
    }

    /// <summary>
    /// Xoá vĩnh viễn tài khoản của chính mình. Là POST chứ không phải DELETE vì phải gửi
    /// kèm mật khẩu trong body, mà nhiều proxy bỏ body của DELETE.
    /// </summary>
    [HttpPost("delete-account")]
    [Authorize]
    public async Task<IActionResult> DeleteAccount([FromBody] DeleteAccountRequest request)
    {
        await _authService.DeleteAccountAsync(request);
        return NoContent();
    }

    [HttpPost("forgot-password")]
    [AllowAnonymous]
    public async Task<IActionResult> ForgotPassword([FromBody] ForgotPasswordRequest request)
    {
        await _authService.ForgotPasswordAsync(request.Email);
        return Ok(new { message = Lang.Pick(
            "Nếu email tồn tại, hướng dẫn đặt lại mật khẩu đã được gửi.",
            "If the email exists, password reset instructions have been sent.") });
    }

    /// <summary>Đặt mật khẩu mới bằng token nhận qua email.</summary>
    [HttpPost("reset-password")]
    [AllowAnonymous]
    public async Task<IActionResult> ResetPassword([FromBody] ResetPasswordRequest request)
    {
        await _authService.ResetPasswordAsync(request.Token, request.NewPassword);
        return Ok(new { message = Lang.Pick("Đặt lại mật khẩu thành công.", "Your password has been reset.") });
    }

    /// <summary>Gửi mã xác minh tới email của chính người đang đăng nhập.</summary>
    [HttpPost("email-verification")]
    [Authorize]
    public async Task<ActionResult<EmailVerificationSentDto>> SendEmailVerification()
    {
        return Ok(await _emailVerificationService.SendCodeAsync());
    }

    [HttpPost("email-verification/confirm")]
    [Authorize]
    public async Task<IActionResult> ConfirmEmail([FromBody] ConfirmEmailRequest request)
    {
        await _emailVerificationService.ConfirmAsync(request);
        return NoContent();
    }

    /// <summary>
    /// Hồ sơ của chính người đang đăng nhập. App gọi khi mở lại để biết token còn sống
    /// hay không và lấy tên/ảnh đại diện.
    /// </summary>
    [HttpGet("me")]
    [Authorize]
    public async Task<ActionResult<CurrentUserDto>> Me()
    {
        return Ok(await _authService.GetCurrentUserAsync());
    }

    /// <summary>
    /// Sửa hồ sơ của chính người đang đăng nhập (họ tên, số điện thoại, ngày sinh, địa
    /// chỉ, ảnh đại diện). Chỉ dành cho tài khoản khách hàng.
    /// </summary>
    [HttpPut("profile")]
    [Authorize]
    public async Task<ActionResult<CurrentUserDto>> UpdateProfile([FromBody] UpdateCustomerRequest request)
    {
        return Ok(await _authService.UpdateProfileAsync(request));
    }

    /// <summary>
    /// Đăng xuất. Gửi kèm refreshToken để chỉ thoát thiết bị hiện tại; bỏ trống thì
    /// thoát mọi thiết bị.
    /// </summary>
    [HttpPost("logout")]
    [Authorize]
    public async Task<IActionResult> Logout([FromBody] LogoutRequest? request)
    {
        await _authService.LogoutAsync(request?.RefreshToken);
        return NoContent();
    }

    [HttpPost("refresh")]
    [AllowAnonymous]
    public async Task<ActionResult<LoginResponse>> RefreshToken([FromBody] RefreshTokenRequest request)
    {
        var response = await _authService.RefreshTokenAsync(request.RefreshToken);
        return Ok(response);
    }
}
