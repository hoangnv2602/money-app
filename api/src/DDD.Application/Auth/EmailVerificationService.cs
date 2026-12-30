using System.Security.Cryptography;
using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.Customers;
using DDD.Exceptions;

namespace DDD.Auth;

public class EmailVerificationService : IEmailVerificationService
{
    private const int MaxAttempts = 5;
    private const int MaxSendsPerDay = 10;
    private static readonly TimeSpan Lifetime = TimeSpan.FromMinutes(15);
    private static readonly TimeSpan ResendDelay = TimeSpan.FromSeconds(60);

    private readonly ICustomerRepository _customerRepository;
    private readonly IEmailVerificationCodeRepository _codeRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly IEmailService _emailService;
    private readonly ICurrentUser _currentUser;

    public EmailVerificationService(
        ICustomerRepository customerRepository,
        IEmailVerificationCodeRepository codeRepository,
        IPasswordHasher passwordHasher,
        IEmailService emailService,
        ICurrentUser currentUser)
    {
        _customerRepository = customerRepository;
        _codeRepository = codeRepository;
        _passwordHasher = passwordHasher;
        _emailService = emailService;
        _currentUser = currentUser;
    }

    public async Task<EmailVerificationSentDto> SendCodeAsync()
    {
        var customer = await RequireMeAsync();
        if (customer.EmailVerified)
            return new EmailVerificationSentDto { Email = customer.Email, AlreadyVerified = true };

        var now = DateTime.UtcNow;
        var previous = await _codeRepository.GetAsync(customer.Id);

        if (previous != null && previous.SentAt + ResendDelay > now)
        {
            return new EmailVerificationSentDto
            {
                Email = customer.Email,
                ResendAfterSeconds = (int)Math.Ceiling((previous.SentAt + ResendDelay - now).TotalSeconds)
            };
        }

        var sameWindow = previous != null && previous.WindowStartedAt > now.AddDays(-1);
        if (sameWindow && previous!.SendCount >= MaxSendsPerDay)
            throw new ArgumentException("Hôm nay bạn đã xin quá nhiều mã. Vui lòng thử lại vào ngày mai.");

        var code = RandomNumberGenerator.GetInt32(1_000_000).ToString("D6");

        // Gửi trước, lưu sau: thư không đi được thì mã cũ vẫn dùng được và được xin lại ngay.
        if (!await _emailService.SendVerificationCodeEmailAsync(customer.Email, code, (int)Lifetime.TotalMinutes))
            throw new InvalidOperationException("Chưa gửi được email. Vui lòng thử lại sau ít phút.");

        await _codeRepository.SaveAsync(new EmailVerificationCode
        {
            CustomerId = customer.Id,
            CodeHash = _passwordHasher.Hash(code),
            ExpiresAt = now + Lifetime,
            SentAt = now,
            SendCount = sameWindow ? previous!.SendCount + 1 : 1,
            WindowStartedAt = sameWindow ? previous!.WindowStartedAt : now
        });

        return new EmailVerificationSentDto
        {
            Email = customer.Email,
            ResendAfterSeconds = (int)ResendDelay.TotalSeconds
        };
    }

    public async Task ConfirmAsync(ConfirmEmailRequest request)
    {
        var customer = await RequireMeAsync();
        if (customer.EmailVerified) return;

        var stored = await _codeRepository.GetAsync(customer.Id);

        if (stored == null || !await _codeRepository.TryUseAttemptAsync(customer.Id, MaxAttempts, DateTime.UtcNow))
            throw new ArgumentException("Mã đã hết hạn hoặc nhập sai quá nhiều lần. Hãy xin mã mới.");

        if (!_passwordHasher.Verify((request.Code ?? string.Empty).Trim(), stored.CodeHash))
            throw new ArgumentException("Mã không đúng. Hãy kiểm tra lại email mới nhất.");

        await _customerRepository.MarkEmailVerifiedAsync(customer.Id);
        await _codeRepository.DeleteAsync(customer.Id);
    }

    private async Task<Customer> RequireMeAsync()
    {
        var customerId = _currentUser.CustomerId
            ?? throw new ForbiddenAccessException("Chỉ tài khoản khách hàng mới cần xác minh email.");

        return await _customerRepository.GetByIdAsync(customerId)
            ?? throw new InvalidCredentialsException("Phiên đăng nhập không hợp lệ.");
    }
}
