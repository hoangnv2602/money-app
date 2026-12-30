using DDD.Customers;

namespace DDD.Auth;

public interface IAuthService
{
    /// <exception cref="DDD.Exceptions.DeviceLimitReachedException">
    /// Tài khoản khách hàng đã dùng hết số thiết bị của gói.
    /// </exception>
    Task<LoginResponse> LoginAsync(LoginRequest request);

    /// <summary>
    /// Đăng nhập/đăng ký bằng Google: email đã xác thực chưa từng thấy thì tự tạo tài
    /// khoản khách hàng mới (không cần bước đăng ký riêng), đã có thì đăng nhập luôn.
    /// </summary>
    /// <exception cref="DDD.Exceptions.DeviceLimitReachedException">
    /// Tài khoản khách hàng đã dùng hết số thiết bị của gói.
    /// </exception>
    Task<LoginResponse> GoogleLoginAsync(GoogleLoginRequest request);

    /// <summary>Bước một của đăng ký: gửi mã tới email. Chưa tạo tài khoản nào.</summary>
    /// <exception cref="ArgumentException">Email không hợp lệ hoặc đã nhận quá nhiều mã.</exception>
    /// <exception cref="InvalidOperationException">Email đã có tài khoản, hoặc không gửi được thư.</exception>
    Task<EmailVerificationSentDto> SendRegistrationCodeAsync(SendRegistrationCodeRequest request);

    /// <summary>Bước hai: đúng mã thì mới tạo tài khoản, và email coi như đã xác minh.</summary>
    /// <exception cref="ArgumentException">Mã sai hoặc hết hạn.</exception>
    Task<LoginResponse> RegisterAsync(RegisterRequest request);
    Task<LoginResponse> AdminRegisterAsync(string email, string password, string fullName, string? phoneNumber, Guid? roleId);
    Task<LoginResponse> RefreshTokenAsync(string refreshToken);

    /// <summary>Hồ sơ của chính người đang gọi, suy từ token chứ không nhận id từ client.</summary>
    Task<CurrentUserDto> GetCurrentUserAsync();

    /// <summary>
    /// Sửa hồ sơ của chính người đang đăng nhập (họ tên, số điện thoại, ngày sinh, địa
    /// chỉ, ảnh đại diện). Chỉ dành cho tài khoản khách hàng — token admin bị từ chối.
    /// Trường nào null trong request nghĩa là không đổi.
    /// </summary>
    Task<CurrentUserDto> UpdateProfileAsync(UpdateCustomerRequest request);

    /// <summary>Thu hồi refresh token của phiên hiện tại; bỏ trống thì thu hồi mọi phiên.</summary>
    Task LogoutAsync(string? refreshToken);
    /// <summary>
    /// Đổi mật khẩu của chính người đang đăng nhập. Sai mật khẩu hiện tại thì từ chối.
    /// [logoutAllDevices] true thì thu hồi mọi phiên (kể cả phiên đang gọi) để mọi
    /// thiết bị phải đăng nhập lại; false thì chỉ đổi mật khẩu, giữ nguyên phiên đang
    /// đăng nhập — người dùng tự chọn ở màn đổi mật khẩu.
    /// </summary>
    Task ChangePasswordAsync(string currentPassword, string newPassword, bool logoutAllDevices);

    /// <summary>
    /// Xoá vĩnh viễn tài khoản khách hàng đang đăng nhập cùng toàn bộ dữ liệu của họ.
    /// Không khôi phục được.
    /// </summary>
    Task DeleteAccountAsync(DeleteAccountRequest request);

    Task ForgotPasswordAsync(string email);
    Task ResetPasswordAsync(string token, string newPassword);
}
