using DDD.Abstractions.Infrastructure;
using DDD.Auth;
using DDD.Localization;
using DDD.Wallets;

namespace DDD.Customers;

public class CustomerService : ICustomerService
{
    private readonly ICustomerRepository _customerRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly IRefreshTokenRepository _refreshTokens;

    public CustomerService(
        ICustomerRepository customerRepository,
        IWalletRepository walletRepository,
        IPasswordHasher passwordHasher,
        IRefreshTokenRepository refreshTokens)
    {
        _customerRepository = customerRepository;
        _walletRepository = walletRepository;
        _passwordHasher = passwordHasher;
        _refreshTokens = refreshTokens;
    }

    public async Task<CustomerDto?> GetByIdAsync(Guid id)
    {
        var customer = await _customerRepository.GetByIdAsync(id);
        return customer == null ? null : MapToDto(customer);
    }

    public async Task<List<CustomerDto>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null)
    {
        var customers = await _customerRepository.GetAllAsync(page, pageSize, search, status);
        return customers.Select(MapToDto).ToList();
    }

    public async Task<int> GetTotalCountAsync(string? search = null, string? status = null)
    {
        return await _customerRepository.GetTotalCountAsync(search, status);
    }

    public async Task<CustomerDto> CreateAsync(CreateCustomerRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Password) || request.Password.Length < 6)
            throw new ArgumentException(Lang.Pick(
                "Mật khẩu phải có ít nhất 6 ký tự.",
                "Password must be at least 6 characters."));

        // Check if email already exists
        var existing = await _customerRepository.GetByEmailAsync(request.Email);
        if (existing != null)
            throw new InvalidOperationException(Lang.Pick("Email này đã có tài khoản.", "This email already has an account."));

        var customer = new Customer
        {
            Email = request.Email,
            PasswordHash = _passwordHasher.Hash(request.Password),
            FullName = request.FullName,
            PhoneNumber = request.PhoneNumber,
            IsActive = true
        };

        await _customerRepository.AddAsync(customer);
        return MapToDto(customer);
    }

    public async Task<CustomerDto> UpdateAsync(Guid id, UpdateCustomerRequest request)
    {
        var customer = await _customerRepository.GetByIdAsync(id);
        if (customer == null) throw new InvalidOperationException(Lang.Pick("Không tìm thấy khách hàng.", "Customer not found."));

        if (request.FullName != null)
        {
            EnsureTextFits(request.FullName, 100, Lang.Pick("Họ và tên", "Full name"));
            customer.FullName = request.FullName;
        }

        if (request.PhoneNumber != null)
        {
            EnsureTextFits(request.PhoneNumber, 20, Lang.Pick("Số điện thoại", "Phone number"));
            customer.PhoneNumber = request.PhoneNumber;
        }

        if (request.AvatarUrl != null)
        {
            EnsureTextFits(request.AvatarUrl, 255, Lang.Pick("Ảnh đại diện", "Profile photo"));
            customer.AvatarUrl = request.AvatarUrl;
        }

        if (request.Address != null)
        {
            EnsureTextFits(request.Address, 500, Lang.Pick("Địa chỉ", "Address"));
            customer.Address = request.Address;
        }

        if (request.DateOfBirth.HasValue)
        {
            EnsureHasTimeZone(request.DateOfBirth.Value, Lang.Pick("Ngày sinh", "Date of birth"));
            customer.DateOfBirth = request.DateOfBirth;
        }

        customer.UpdatedAt = DateTime.UtcNow;
        await _customerRepository.UpdateAsync(customer);
        return MapToDto(customer);
    }

    public async Task<CustomerDto> SetActiveAsync(Guid id, bool isActive)
    {
        var customer = await _customerRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy khách hàng.", "Customer not found."));

        customer.IsActive = isActive;
        customer.UpdatedAt = DateTime.UtcNow;
        await _customerRepository.UpdateAsync(customer);

        // Máy đang đăng nhập sẽ bị đẩy ra ở lần làm mới phiên kế tiếp.
        if (!isActive) await _refreshTokens.DeleteByCustomerIdAsync(id);

        return MapToDto(customer);
    }

    private static void EnsureTextFits(string value, int maxLength, string field)
    {
        if (value.Length > maxLength)
            throw new ArgumentException(Lang.Pick(
                $"{field} không được dài quá {maxLength} ký tự.",
                $"{field} can't be longer than {maxLength} characters."));
    }

    /// <summary>
    /// Cột <c>DateOfBirth</c> là <c>timestamp with time zone</c>; Npgsql từ chối
    /// <c>DateTime</c> có <c>Kind=Unspecified</c>. Server không đoán hộ được múi giờ.
    /// </summary>
    private static void EnsureHasTimeZone(DateTime value, string field)
    {
        if (value.Kind == DateTimeKind.Unspecified)
            throw new ArgumentException(Lang.Pick(
                $"{field} phải kèm múi giờ, ví dụ 2026-08-22T10:00:00Z.",
                $"{field} must include a time zone, for example 2026-08-22T10:00:00Z."));
    }

    public async Task DeleteAsync(Guid id)
    {
        await _customerRepository.DeleteAsync(id);
    }

    private static CustomerDto MapToDto(Customer customer)
    {
        return new CustomerDto
        {
            Id = customer.Id,
            Email = customer.Email,
            FullName = customer.FullName,
            PhoneNumber = customer.PhoneNumber,
            AvatarUrl = customer.AvatarUrl,
            Address = customer.Address,
            DateOfBirth = customer.DateOfBirth,
            LastLoginAt = customer.LastLoginAt,
            IsActive = customer.IsActive,
            EmailVerified = customer.EmailVerified,
            CreatedAt = customer.CreatedAt
        };
    }
}
