using DDD.Abstractions;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Localization;

namespace DDD.Auth;

/// <summary>
/// Xác minh bù cho tài khoản có sẵn mà chưa xác minh: tạo từ trang quản trị, hoặc đăng ký
/// từ trước khi có bước nhập mã. Đăng ký mới thì xác minh ngay trong lúc đăng ký.
/// </summary>
public class EmailVerificationService : IEmailVerificationService
{
    private readonly ICustomerRepository _customerRepository;
    private readonly IEmailCodeService _emailCodeService;
    private readonly ICurrentUser _currentUser;

    public EmailVerificationService(
        ICustomerRepository customerRepository,
        IEmailCodeService emailCodeService,
        ICurrentUser currentUser)
    {
        _customerRepository = customerRepository;
        _emailCodeService = emailCodeService;
        _currentUser = currentUser;
    }

    public async Task<EmailVerificationSentDto> SendCodeAsync()
    {
        var customer = await RequireMeAsync();

        return customer.EmailVerified
            ? new EmailVerificationSentDto { Email = customer.Email, AlreadyVerified = true }
            : await _emailCodeService.SendAsync(customer.Email);
    }

    public async Task ConfirmAsync(ConfirmEmailRequest request)
    {
        var customer = await RequireMeAsync();
        if (customer.EmailVerified) return;

        await _emailCodeService.EnsureCorrectAsync(customer.Email, request.Code);
        await _customerRepository.MarkEmailVerifiedAsync(customer.Id);
        await _emailCodeService.ForgetAsync(customer.Email);
    }

    private async Task<Customer> RequireMeAsync()
    {
        var customerId = _currentUser.CustomerId
            ?? throw new ForbiddenAccessException(Lang.Pick(
                "Chỉ tài khoản khách hàng mới cần xác minh email.",
                "Only customer accounts need to verify their email."));

        return await _customerRepository.GetByIdAsync(customerId)
            ?? throw new InvalidCredentialsException(Lang.Pick(
                "Phiên đăng nhập không hợp lệ.",
                "Invalid session. Please log in again."));
    }
}
