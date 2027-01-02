using DDD.Localization;
using System.Net.Mail;
using System.Security.Cryptography;
using DDD.Abstractions.Infrastructure;
using DDD.Abstractions;
using DDD.AdminUsers;
using DDD.Customers;
using DDD.Devices;
using DDD.Exceptions;
using DDD.Notifications;
using DDD.Roles;

namespace DDD.Auth;

public class AuthService : IAuthService
{
    private readonly ICustomerRepository _customerRepository;
    private readonly IAdminRepository _adminRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly IJwtService _jwtService;
    private readonly INotificationService _notificationService;
    private readonly AuthOptions _authOptions;
    private readonly ICurrentUser _currentUser;
    private readonly IPasswordResetTokenRepository _passwordResetTokenRepository;
    private readonly IEmailService _emailService;
    private readonly ICustomerDeviceService _deviceService;
    private readonly IGoogleAuthVerifier _googleAuthVerifier;
    private readonly ICustomerService _customerService;
    private readonly IEmailCodeService _emailCodeService;

    public AuthService(
        ICustomerRepository customerRepository,
        IAdminRepository adminRepository,
        IRoleRepository roleRepository,
        IRefreshTokenRepository refreshTokenRepository,
        IPasswordHasher passwordHasher,
        IJwtService jwtService,
        INotificationService notificationService,
        AuthOptions authOptions,
        ICurrentUser currentUser,
        IPasswordResetTokenRepository passwordResetTokenRepository,
        IEmailService emailService,
        ICustomerDeviceService deviceService,
        IGoogleAuthVerifier googleAuthVerifier,
        ICustomerService customerService,
        IEmailCodeService emailCodeService)
    {
        _customerRepository = customerRepository;
        _adminRepository = adminRepository;
        _roleRepository = roleRepository;
        _refreshTokenRepository = refreshTokenRepository;
        _passwordHasher = passwordHasher;
        _jwtService = jwtService;
        _notificationService = notificationService;
        _authOptions = authOptions;
        _currentUser = currentUser;
        _passwordResetTokenRepository = passwordResetTokenRepository;
        _emailService = emailService;
        _deviceService = deviceService;
        _googleAuthVerifier = googleAuthVerifier;
        _customerService = customerService;
        _emailCodeService = emailCodeService;
    }

    public async Task<LoginResponse> LoginAsync(LoginRequest request)
    {
        var email = request.Email;
        var password = request.Password;

        // Try admin first
        var admin = await _adminRepository.GetByEmailAsync(email);
        if (admin != null)
        {
            var isValid = _passwordHasher.Verify(password, admin.PasswordHash);
            if (!isValid)
                throw new InvalidCredentialsException();
            EnsureNotLocked(admin.IsActive);

            admin.LastLoginAt = DateTime.UtcNow;
            await _adminRepository.UpdateAsync(admin);

            var token = _jwtService.GenerateToken(
                userId: admin.Id,
                email: admin.Email,
                role: admin.Role?.Name ?? "Admin",
                customerId: null
            );

            return new LoginResponse
            {
                AccessToken = token,
                RefreshToken = "",
                ExpiresAt = DateTime.UtcNow.AddMinutes(_authOptions.AccessTokenLifetimeMinutes),
                Admin = new DDD.Auth.AdminDto
                {
                    Id = admin.Id,
                    Email = admin.Email,
                    FullName = admin.FullName,
                    PhoneNumber = admin.PhoneNumber,
                    AvatarUrl = admin.AvatarUrl,
                    RoleId = admin.RoleId
                }
            };
        }

        // Try customer
        var customer = await _customerRepository.GetByEmailAsync(email);
        if (customer == null)
            throw new InvalidCredentialsException();

        var customerValid = _passwordHasher.Verify(password, customer.PasswordHash);
        if (!customerValid)
            throw new InvalidCredentialsException();
        EnsureNotLocked(customer.IsActive);

        // Ghi nhận thiết bị trước khi cấp token: hết hạn mức thì phải là đăng nhập thất
        // bại, không phải cấp token rồi mới báo lỗi.
        var deviceId = await _deviceService.RegisterForLoginAsync(
            customer.Id,
            RequireDevice(request.Device),
            request.RevokeDeviceId);

        customer.LastLoginAt = DateTime.UtcNow;
        await _customerRepository.UpdateAsync(customer);

        var customerToken = _jwtService.GenerateToken(
            userId: customer.Id,
            email: customer.Email,
            role: "Customer",
            customerId: customer.Id
        );

        var refreshToken = await IssueRefreshTokenAsync(customer.Id, deviceId);

        return new LoginResponse
        {
            AccessToken = customerToken,
            RefreshToken = refreshToken,
            ExpiresAt = DateTime.UtcNow.AddMinutes(_authOptions.AccessTokenLifetimeMinutes),
            Customer = new AuthenticatedCustomerDto
            {
                Id = customer.Id,
                Email = customer.Email,
                FullName = customer.FullName,
                PhoneNumber = customer.PhoneNumber,
                AvatarUrl = customer.AvatarUrl,
                Address = customer.Address,
                DateOfBirth = customer.DateOfBirth,
                EmailVerified = customer.EmailVerified
            }
        };
    }

    /// <summary>
    /// Google đã xác thực email hộ nên không cần mật khẩu: email chưa từng thấy thì tự
    /// tạo tài khoản mới ngay tại đây, đã có thì đăng nhập vào đúng tài khoản đó (kể cả
    /// khi tài khoản ban đầu tạo bằng email/mật khẩu — cùng email nghĩa là cùng người).
    /// </summary>
    public async Task<LoginResponse> GoogleLoginAsync(GoogleLoginRequest request)
    {
        var payload = await _googleAuthVerifier.VerifyAsync(request.IdToken);

        if (!payload.EmailVerified)
            throw new InvalidCredentialsException(Lang.Pick(
                "Email Google chưa được xác thực.",
                "This Google email hasn't been verified."));

        var customer = await _customerRepository.GetByEmailAsync(payload.Email);

        if (customer == null)
        {
            customer = new Customer
            {
                Email = payload.Email,
                // Không ai đăng nhập được bằng mật khẩu này — giá trị ngẫu nhiên không ai
                // biết. Tài khoản tạo qua Google chỉ vào lại được bằng Google, trừ khi
                // người dùng tự đặt mật khẩu qua "Quên mật khẩu" sau này.
                PasswordHash = _passwordHasher.Hash(Guid.NewGuid().ToString()),
                FullName = string.IsNullOrWhiteSpace(payload.FullName) ? payload.Email : payload.FullName,
                IsActive = true,
                EmailVerified = true,
                CreatedAt = DateTime.UtcNow
            };

            await _customerRepository.AddAsync(customer);

            _ = Task.Run(async () =>
            {
                try
                {
                    await _notificationService.NotifyNewUserRegisteredAsync(new NewUserRegisteredEvent(
                        UserId: customer.Id,
                        FullName: customer.FullName,
                        Email: customer.Email,
                        CreatedAt: customer.CreatedAt
                    ));
                }
                catch (Exception)
                {
                    // Logged by NotificationService internally
                }
            });
        }
        else if (!customer.IsActive)
        {
            throw new ForbiddenAccessException(Lang.Pick("Tài khoản đã bị khoá.", "This account has been locked."));
        }
        else if (!customer.EmailVerified)
        {
            // Tài khoản này do ai đó tạo bằng mật khẩu mà chưa từng chứng minh giữ email, còn
            // người đang vào thì Google vừa chứng minh. Giữ mật khẩu và phiên cũ là để kẻ đăng
            // ký trước bằng email người khác cùng ngồi trong tài khoản này. Lưu ngay, vì bước
            // ghi thiết bị bên dưới có thể ném lỗi hết hạn mức.
            customer.PasswordHash = _passwordHasher.Hash(Guid.NewGuid().ToString());
            customer.EmailVerified = true;
            await _customerRepository.UpdateAsync(customer);
            await _refreshTokenRepository.DeleteByCustomerIdAsync(customer.Id);
        }

        var deviceId = await _deviceService.RegisterForLoginAsync(
            customer.Id,
            RequireDevice(request.Device),
            request.RevokeDeviceId);

        customer.LastLoginAt = DateTime.UtcNow;
        await _customerRepository.UpdateAsync(customer);

        var accessToken = _jwtService.GenerateToken(
            userId: customer.Id,
            email: customer.Email,
            role: "Customer",
            customerId: customer.Id
        );

        var refreshToken = await IssueRefreshTokenAsync(customer.Id, deviceId);

        return new LoginResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            ExpiresAt = DateTime.UtcNow.AddMinutes(_authOptions.AccessTokenLifetimeMinutes),
            Customer = new AuthenticatedCustomerDto
            {
                Id = customer.Id,
                Email = customer.Email,
                FullName = customer.FullName,
                PhoneNumber = customer.PhoneNumber,
                AvatarUrl = customer.AvatarUrl,
                Address = customer.Address,
                DateOfBirth = customer.DateOfBirth,
                EmailVerified = customer.EmailVerified
            }
        };
    }

    public async Task<EmailVerificationSentDto> SendRegistrationCodeAsync(SendRegistrationCodeRequest request)
    {
        var email = ValidateEmail(request.Email);
        await EnsureEmailIsFreeAsync(email);
        return await _emailCodeService.SendAsync(email);
    }

    private async Task EnsureEmailIsFreeAsync(string email)
    {
        if (await _customerRepository.GetByEmailAsync(email) != null)
            throw new InvalidOperationException(
                Lang.Pick(
                    "Email này đã có tài khoản. Nếu đây là email của bạn, hãy dùng Quên mật khẩu để vào.",
                    "This email already has an account. If it's yours, use Forgot password to get in."));
    }

    private static string ValidateEmail(string? value)
    {
        var email = (value ?? string.Empty).Trim();

        // So lại Address vì MailAddress nhận cả dạng "Tên <a@b.com>".
        return email.Length <= 255
            && MailAddress.TryCreate(email, out var parsed)
            && parsed.Address == email
            && parsed.Host.Contains('.')
                ? email
                : throw new ArgumentException(Lang.Pick("Email không hợp lệ.", "Invalid email address."));
    }

    /// <summary>
    /// Đăng ký tài khoản khách hàng (app mobile). Trả về token dùng được ngay để app vào
    /// thẳng màn hình chính — bắt đăng nhập lại sau khi vừa đăng ký là thừa một bước.
    /// Đồng thời bắn thông báo realtime cho web admin.
    /// </summary>
    public async Task<LoginResponse> RegisterAsync(RegisterRequest request)
    {
        var email = ValidateEmail(request.Email);
        var password = request.Password;
        var fullName = (request.FullName ?? string.Empty).Trim();
        var phoneNumber = request.PhoneNumber?.Trim();

        if (fullName.Length is 0 or > 100)
            throw new ArgumentException(Lang.Pick(
                "Họ tên phải có từ 1 đến 100 ký tự.",
                "Full name must be 1 to 100 characters."));
        if (string.IsNullOrWhiteSpace(password) || password.Length < 6)
            throw new ArgumentException(Lang.Pick(
                "Mật khẩu phải có ít nhất 6 ký tự.",
                "Password must be at least 6 characters."));
        if (phoneNumber?.Length > 20)
            throw new ArgumentException(Lang.Pick(
                "Số điện thoại không được dài quá 20 ký tự.",
                "Phone number can't be longer than 20 characters."));

        var device = RequireDevice(request.Device);

        await EnsureEmailIsFreeAsync(email);
        await _emailCodeService.EnsureCorrectAsync(email, request.Code);

        var customer = new Customer
        {
            Email = email,
            PasswordHash = _passwordHasher.Hash(password),
            FullName = fullName,
            PhoneNumber = phoneNumber,
            IsActive = true,
            EmailVerified = true,
            CreatedAt = DateTime.UtcNow
        };

        await _customerRepository.AddAsync(customer);
        await _emailCodeService.ForgetAsync(email);

        // Fire-and-forget: push notification to admin web clients
        _ = Task.Run(async () =>
        {
            try
            {
                await _notificationService.NotifyNewUserRegisteredAsync(new NewUserRegisteredEvent(
                    UserId: customer.Id,
                    FullName: customer.FullName,
                    Email: customer.Email,
                    CreatedAt: customer.CreatedAt
                ));
            }
            catch (Exception)
            {
                // Logged by NotificationService internally
            }
        });

        var accessToken = _jwtService.GenerateToken(
            userId: customer.Id,
            email: customer.Email,
            role: "Customer",
            customerId: customer.Id
        );

        // Tài khoản mới chưa có gói nên hạn mức là free tier — thiết bị đầu tiên luôn vừa.
        var newDeviceId = await _deviceService.RegisterForLoginAsync(customer.Id, device);

        var refreshToken = await IssueRefreshTokenAsync(customer.Id, newDeviceId);

        return new LoginResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            ExpiresAt = DateTime.UtcNow.AddMinutes(_authOptions.AccessTokenLifetimeMinutes),
            Customer = new AuthenticatedCustomerDto
            {
                Id = customer.Id,
                Email = customer.Email,
                FullName = customer.FullName,
                PhoneNumber = customer.PhoneNumber,
                Address = customer.Address,
                DateOfBirth = customer.DateOfBirth,
                EmailVerified = customer.EmailVerified
            }
        };
    }

    /// <summary>
    /// Thiếu thông tin thiết bị là 400 chứ không phải bỏ qua: không có deviceId thì không
    /// đếm được thiết bị, và hạn mức theo gói trở thành vô nghĩa.
    /// </summary>
    private static DeviceRegistrationDto RequireDevice(DeviceRegistrationDto? device)
        => device is null || string.IsNullOrWhiteSpace(device.DeviceId)
            ? throw new ArgumentException(Lang.Pick("Thiếu thông tin thiết bị.", "Device information is missing."))
            : device;

    /// <summary>
    /// Register a new admin account (for webadmin).
    /// If no roleId is provided, admin will be created without a role (can be assigned later)
    /// </summary>
    public async Task<LoginResponse> AdminRegisterAsync(string email, string password, string fullName, string? phoneNumber, Guid? roleId)
    {
        // Open only for the very first admin; after that it takes an admin to create an admin.
        var existingAdmins = await _adminRepository.GetAllAsync(page: 1, pageSize: 1);
        if (existingAdmins.Total > 0 && !_currentUser.IsAdmin)
            throw new ForbiddenAccessException(Lang.Pick(
                "Chỉ quản trị viên mới tạo được tài khoản quản trị.",
                "Only administrators can create admin accounts."));

        // Check if email already exists in admins
        var existingAdmin = await _adminRepository.GetByEmailAsync(email);
        if (existingAdmin != null)
            throw new InvalidOperationException(Lang.Pick(
                "Email này đã là tài khoản quản trị.",
                "This email already belongs to an admin account."));

        // Also check if email exists in customers (optional - you may want to prevent same email across tables)
        var existingCustomer = await _customerRepository.GetByEmailAsync(email);
        if (existingCustomer != null)
            throw new InvalidOperationException(Lang.Pick(
                "Email này đã là tài khoản khách hàng.",
                "This email already belongs to a customer account."));

        // Validate role exists if provided
        Guid? validatedRoleId = null;
        if (roleId.HasValue && roleId.Value != Guid.Empty)
        {
            var role = await _roleRepository.GetByIdAsync(roleId.Value);
            if (role != null)
            {
                validatedRoleId = roleId;
            }
        }

        var admin = new Admin
        {
            Email = email,
            PasswordHash = _passwordHasher.Hash(password),
            FullName = fullName,
            PhoneNumber = phoneNumber,
            RoleId = validatedRoleId,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _adminRepository.AddAsync(admin);

        return new LoginResponse
        {
            AccessToken = "",
            RefreshToken = "",
            ExpiresAt = DateTime.UtcNow.AddHours(1),
            Admin = new DDD.Auth.AdminDto
            {
                Id = admin.Id,
                Email = admin.Email,
                FullName = admin.FullName,
                PhoneNumber = admin.PhoneNumber,
                RoleId = admin.RoleId
            }
        };
    }

    /// <summary>Gọi sau khi mật khẩu đã đúng, không thì ai cũng dò được tài khoản nào đang bị khoá.</summary>
    private static void EnsureNotLocked(bool isActive)
    {
        if (!isActive)
            throw new ForbiddenAccessException(Lang.Pick("Tài khoản đã bị khoá.", "This account has been locked."));
    }

    public async Task<LoginResponse> RefreshTokenAsync(string refreshToken)
    {
        var token = await _refreshTokenRepository.GetByTokenHashAsync(HashToken(refreshToken));
        if (token == null || !token.IsUsable(DateTime.UtcNow))
            throw new InvalidCredentialsException(Lang.Pick(
                "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.",
                "Your session has expired. Please log in again."));

        var customer = await _customerRepository.GetByIdAsync(token.CustomerId)
            ?? throw new InvalidCredentialsException(Lang.Pick(
                "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.",
                "Your session has expired. Please log in again."));

        // 401 chứ không phải 403: client coi 401 lúc làm mới phiên là phải đăng nhập lại.
        if (!customer.IsActive)
            throw new InvalidCredentialsException(Lang.Pick("Tài khoản đã bị khoá.", "This account has been locked."));

        // Rotate: the presented token is burned and replaced.
        token.RevokedAt = DateTime.UtcNow;
        await _refreshTokenRepository.UpdateAsync(token);

        var newRefreshToken = await IssueRefreshTokenAsync(customer.Id, token.CustomerDeviceId);

        // Đóng dấu thiết bị còn dùng, để lúc đầy hạn mức người dùng biết cái nào nên bỏ.
        if (token.CustomerDeviceId is { } deviceId)
            await _deviceService.TouchAsync(deviceId);

        var accessToken = _jwtService.GenerateToken(
            userId: customer.Id,
            email: customer.Email,
            role: "Customer",
            customerId: customer.Id
        );

        return new LoginResponse
        {
            AccessToken = accessToken,
            RefreshToken = newRefreshToken,
            ExpiresAt = DateTime.UtcNow.AddMinutes(_authOptions.AccessTokenLifetimeMinutes)
        };
    }

    /// <summary>
    /// Hồ sơ của người đang đăng nhập, lấy theo token. Không nhận id từ client nên
    /// không ai xem được hồ sơ người khác qua endpoint này.
    /// </summary>
    public async Task<CurrentUserDto> GetCurrentUserAsync()
    {
        var userId = _currentUser.UserId
            ?? throw new InvalidCredentialsException(Lang.Pick(
                "Phiên đăng nhập không hợp lệ.",
                "Invalid session. Please log in again."));

        if (_currentUser.IsAdmin)
        {
            var admin = await _adminRepository.GetByIdAsync(userId)
                ?? throw new InvalidCredentialsException(Lang.Pick(
                    "Phiên đăng nhập không hợp lệ.",
                    "Invalid session. Please log in again."));

            // Tài khoản bị khoá sau khi token đã phát hành thì phiên phải chết theo.
            if (!admin.IsActive)
                throw new ForbiddenAccessException(Lang.Pick("Tài khoản đã bị khoá.", "This account has been locked."));

            return new CurrentUserDto
            {
                Admin = new AdminDto
                {
                    Id = admin.Id,
                    Email = admin.Email,
                    FullName = admin.FullName,
                    PhoneNumber = admin.PhoneNumber,
                    AvatarUrl = admin.AvatarUrl,
                    RoleId = admin.RoleId,
                    RoleName = admin.Role?.Name ?? string.Empty
                }
            };
        }

        var customer = await _customerRepository.GetByIdAsync(userId)
            ?? throw new InvalidCredentialsException(Lang.Pick(
                "Phiên đăng nhập không hợp lệ.",
                "Invalid session. Please log in again."));

        if (!customer.IsActive)
            throw new ForbiddenAccessException(Lang.Pick("Tài khoản đã bị khoá.", "This account has been locked."));

        return new CurrentUserDto
        {
            Customer = new AuthenticatedCustomerDto
            {
                Id = customer.Id,
                Email = customer.Email,
                FullName = customer.FullName,
                PhoneNumber = customer.PhoneNumber,
                AvatarUrl = customer.AvatarUrl,
                Address = customer.Address,
                DateOfBirth = customer.DateOfBirth,
                EmailVerified = customer.EmailVerified
            }
        };
    }

    /// <summary>
    /// Sửa hồ sơ của chính người đang đăng nhập. Chỉ áp dụng cho khách hàng — token
    /// admin không có id khách hàng nên bị từ chối ngay, không lẫn với hồ sơ admin.
    /// </summary>
    public async Task<CurrentUserDto> UpdateProfileAsync(UpdateCustomerRequest request)
    {
        var customerId = _currentUser.CustomerId
            ?? throw new ForbiddenAccessException(Lang.Pick(
                "Chỉ tài khoản khách hàng mới sửa được hồ sơ này.",
                "Only customer accounts can edit this profile."));

        var updated = await _customerService.UpdateAsync(customerId, request);

        return new CurrentUserDto
        {
            Customer = new AuthenticatedCustomerDto
            {
                Id = updated.Id,
                Email = updated.Email,
                FullName = updated.FullName,
                PhoneNumber = updated.PhoneNumber,
                AvatarUrl = updated.AvatarUrl,
                Address = updated.Address,
                DateOfBirth = updated.DateOfBirth,
                EmailVerified = updated.EmailVerified
            }
        };
    }

    /// <summary>
    /// Đăng xuất. Có refresh token thì chỉ thu hồi đúng phiên đó (các thiết bị khác vẫn
    /// đăng nhập); không truyền thì thu hồi mọi phiên của tài khoản.
    /// Access token là JWT nên vẫn sống tới lúc hết hạn — đó là lý do vòng đời của nó ngắn.
    /// </summary>
    public async Task LogoutAsync(string? refreshToken)
    {
        var customerId = _currentUser.CustomerId;

        // Token admin không có refresh token nên không có gì để thu hồi.
        if (customerId is not { } id)
            return;

        if (!string.IsNullOrWhiteSpace(refreshToken))
        {
            var stored = await _refreshTokenRepository.GetByTokenHashAsync(HashToken(refreshToken));

            // Chỉ thu hồi vé của chính mình; vé của người khác thì lờ đi.
            if (stored != null && stored.CustomerId == id && stored.RevokedAt == null)
            {
                stored.RevokedAt = DateTime.UtcNow;
                await _refreshTokenRepository.UpdateAsync(stored);

                // Đăng xuất phải nhả luôn chỗ trong hạn mức thiết bị, không thì người dùng
                // tự đăng xuất rồi đăng nhập lại vẫn bị chặn vì thiết bị cũ còn chiếm chỗ.
                if (stored.CustomerDeviceId is { } deviceId)
                    await _deviceService.RevokeAsync(deviceId);
            }

            return;
        }

        await _refreshTokenRepository.DeleteByCustomerIdAsync(id);

        // Đăng xuất mọi nơi: nhả toàn bộ hạn mức.
        foreach (var device in await _deviceService.GetMyDevicesAsync(currentDeviceId: null))
            await _deviceService.RevokeAsync(device.Id);
    }

    public async Task ChangePasswordAsync(string currentPassword, string newPassword, bool logoutAllDevices)
    {
        if (string.IsNullOrWhiteSpace(newPassword) || newPassword.Length < 6)
            throw new ArgumentException(Lang.Pick(
                "Mật khẩu mới phải có ít nhất 6 ký tự.",
                "New password must be at least 6 characters."), nameof(newPassword));

        if (currentPassword == newPassword)
            throw new ArgumentException(Lang.Pick(
                "Mật khẩu mới phải khác mật khẩu hiện tại.",
                "New password must be different from the current one."));

        var userId = _currentUser.UserId
            ?? throw new InvalidCredentialsException(Lang.Pick(
                "Phiên đăng nhập không hợp lệ.",
                "Invalid session. Please log in again."));

        if (_currentUser.IsAdmin)
        {
            var admin = await _adminRepository.GetByIdAsync(userId)
                ?? throw new InvalidCredentialsException(Lang.Pick(
                    "Phiên đăng nhập không hợp lệ.",
                    "Invalid session. Please log in again."));

            if (!_passwordHasher.Verify(currentPassword, admin.PasswordHash))
                throw new InvalidCredentialsException(Lang.Pick(
                    "Mật khẩu hiện tại không đúng.",
                    "Current password is incorrect."));

            admin.PasswordHash = _passwordHasher.Hash(newPassword);
            admin.UpdatedAt = DateTime.UtcNow;
            await _adminRepository.UpdateAsync(admin);
            return;
        }

        var customer = await _customerRepository.GetByIdAsync(userId)
            ?? throw new InvalidCredentialsException(Lang.Pick(
                "Phiên đăng nhập không hợp lệ.",
                "Invalid session. Please log in again."));

        if (!_passwordHasher.Verify(currentPassword, customer.PasswordHash))
            throw new InvalidCredentialsException(Lang.Pick("Mật khẩu hiện tại không đúng.", "Current password is incorrect."));

        customer.PasswordHash = _passwordHasher.Hash(newPassword);
        customer.UpdatedAt = DateTime.UtcNow;
        await _customerRepository.UpdateAsync(customer);

        // Mặc định đổi mật khẩu là để cắt truy cập của kẻ khác nên thu hồi mọi phiên,
        // nhưng người dùng có thể chỉ muốn đổi mật khẩu mà vẫn giữ các thiết bị đang
        // đăng nhập (ví dụ chính họ đang dùng cả điện thoại lẫn máy tính).
        if (logoutAllDevices)
            await _refreshTokenRepository.DeleteByCustomerIdAsync(customer.Id);
    }

    public async Task DeleteAccountAsync(DeleteAccountRequest request)
    {
        var customerId = _currentUser.CustomerId
            ?? throw new ForbiddenAccessException(Lang.Pick(
                "Chỉ tài khoản khách hàng mới tự xoá được tài khoản.",
                "Only customer accounts can delete themselves."));

        var customer = await _customerRepository.GetByIdAsync(customerId)
            ?? throw new InvalidCredentialsException(Lang.Pick(
                "Phiên đăng nhập không hợp lệ.",
                "Invalid session. Please log in again."));

        if (!string.IsNullOrWhiteSpace(request.GoogleIdToken))
        {
            var payload = await _googleAuthVerifier.VerifyAsync(request.GoogleIdToken);

            if (!payload.EmailVerified
                || !string.Equals(payload.Email, customer.Email, StringComparison.OrdinalIgnoreCase))
                throw new ArgumentException(Lang.Pick(
                    "Tài khoản Google vừa chọn không khớp với tài khoản đang đăng nhập.",
                    "The Google account you chose doesn't match the one you're logged in with."));
        }
        // Sai mật khẩu ở đây là 400 chứ không phải 401: phiên vẫn hợp lệ, trả 401 thì app
        // tưởng token hết hạn, đi làm mới phiên rồi gửi lại yêu cầu xoá lần nữa.
        else if (string.IsNullOrEmpty(request.Password)
            || !_passwordHasher.Verify(request.Password, customer.PasswordHash))
        {
            throw new ArgumentException(Lang.Pick("Mật khẩu không đúng.", "Incorrect password."));
        }

        await _customerRepository.DeleteAsync(customer.Id);
    }

    /// <summary>
    /// Phát hành vé đặt lại mật khẩu và gửi mail. Luôn trả về bình thường kể cả khi
    /// email không tồn tại — nếu không, endpoint này thành công cụ dò xem ai đã đăng ký.
    /// </summary>
    public async Task ForgotPasswordAsync(string email)
    {
        var normalizedEmail = email.Trim();

        var admin = await _adminRepository.GetByEmailAsync(normalizedEmail);
        var customer = admin == null ? await _customerRepository.GetByEmailAsync(normalizedEmail) : null;

        if (admin == null && customer == null)
            return;

        // Một email có thể tồn tại ở cả hai bảng; vé phải ghi rõ nhắm tới bảng nào,
        // nếu không lúc đặt lại sẽ đổi nhầm mật khẩu của tài khoản kia.
        var userType = admin != null ? AccountType.Admin : AccountType.Customer;

        var now = DateTime.UtcNow;

        // Mỗi lần yêu cầu mới thì vé cũ hết giá trị
        await _passwordResetTokenRepository.InvalidateActiveTokensAsync(normalizedEmail, userType, now);

        var rawToken = GenerateUrlSafeToken();

        await _passwordResetTokenRepository.AddAsync(new PasswordResetToken
        {
            Email = normalizedEmail,
            UserType = userType,
            TokenHash = HashToken(rawToken),
            ExpiresAt = now.AddMinutes(_authOptions.PasswordResetTokenLifetimeMinutes),
            CreatedAt = now
        });

        var page = userType == AccountType.Customer && !string.IsNullOrWhiteSpace(_authOptions.CustomerResetPasswordUrl)
            ? _authOptions.CustomerResetPasswordUrl
            : _authOptions.ResetPasswordUrl;
        var separator = page.Contains('?') ? "&" : "?";
        var resetLink = $"{page}{separator}token={Uri.EscapeDataString(rawToken)}";

        await _emailService.SendPasswordResetEmailAsync(
            normalizedEmail, resetLink, _authOptions.PasswordResetTokenLifetimeMinutes);
    }

    /// <summary>Đổi mật khẩu bằng vé còn hiệu lực. Vé dùng xong bị đánh dấu đã dùng.</summary>
    public async Task ResetPasswordAsync(string token, string newPassword)
    {
        if (string.IsNullOrWhiteSpace(newPassword) || newPassword.Length < 6)
            throw new ArgumentException(Lang.Pick(
                "Mật khẩu mới phải có ít nhất 6 ký tự.",
                "New password must be at least 6 characters."), nameof(newPassword));

        var resetToken = await _passwordResetTokenRepository.GetByTokenHashAsync(HashToken(token));

        var now = DateTime.UtcNow;
        if (resetToken == null || !resetToken.IsUsable(now))
            throw new InvalidOperationException(Lang.Pick(
                "Liên kết đặt lại mật khẩu không hợp lệ hoặc đã hết hạn.",
                "This password reset link is invalid or has expired."));

        var passwordHash = _passwordHasher.Hash(newPassword);

        // Đổi đúng bảng mà vé đã ghi, không dò lần lượt Admin rồi Customer.
        if (resetToken.UserType == AccountType.Admin)
        {
            var admin = await _adminRepository.GetByEmailAsync(resetToken.Email)
                ?? throw new InvalidOperationException(Lang.Pick(
                    "Liên kết đặt lại mật khẩu không hợp lệ hoặc đã hết hạn.",
                    "This password reset link is invalid or has expired."));

            admin.PasswordHash = passwordHash;
            await _adminRepository.UpdateAsync(admin);
        }
        else
        {
            var customer = await _customerRepository.GetByEmailAsync(resetToken.Email)
                ?? throw new InvalidOperationException(Lang.Pick(
                    "Liên kết đặt lại mật khẩu không hợp lệ hoặc đã hết hạn.",
                    "This password reset link is invalid or has expired."));

            customer.PasswordHash = passwordHash;
            // Bấm được liên kết trong thư tức là giữ hộp thư đó.
            customer.EmailVerified = true;
            await _customerRepository.UpdateAsync(customer);

            // Mật khẩu đã đổi thì các phiên cũ phải chết theo
            await _refreshTokenRepository.DeleteByCustomerIdAsync(customer.Id);
        }

        resetToken.UsedAt = now;
        await _passwordResetTokenRepository.UpdateAsync(resetToken);
    }

    private static string GenerateUrlSafeToken()
        => Convert.ToBase64String(RandomNumberGenerator.GetBytes(32))
            .Replace("+", "-").Replace("/", "_").TrimEnd('=');

    private static string HashToken(string rawToken)
        => Convert.ToHexString(SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(rawToken)));

    /// <summary>
    /// Sinh refresh token mới. Chuỗi gốc chỉ trả về cho client một lần duy nhất ở đây;
    /// DB chỉ giữ hash của nó.
    /// </summary>
    private async Task<string> IssueRefreshTokenAsync(Guid customerId, Guid? customerDeviceId)
    {
        // Mọi lối đăng nhập đều qua đây. Bản web không đồng bộ như app nên đây là chỗ duy nhất biết múi giờ và ngôn ngữ của họ.
        if (_currentUser.TimeZone is { Length: > 0 } timeZone)
            await _customerRepository.SetTimeZoneAsync(customerId, timeZone);
        if (_currentUser.Language is { Length: > 0 } language)
            await _customerRepository.SetLanguageAsync(customerId, language);

        var rawToken = GenerateUrlSafeToken();

        await _refreshTokenRepository.AddAsync(new RefreshToken
        {
            CustomerId = customerId,
            CustomerDeviceId = customerDeviceId,
            TokenHash = HashToken(rawToken),
            ExpiresAt = DateTime.UtcNow.AddDays(_authOptions.RefreshTokenLifetimeDays)
        });

        return rawToken;
    }
}
