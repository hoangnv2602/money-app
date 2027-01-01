using DDD.Localization;
using System.Security.Cryptography;
using DDD.Abstractions.Infrastructure;

namespace DDD.Auth;

public class EmailCodeService : IEmailCodeService
{
    private const int MaxAttempts = 5;
    private const int MaxSendsPerDay = 10;
    private static readonly TimeSpan Lifetime = TimeSpan.FromMinutes(15);
    private static readonly TimeSpan ResendDelay = TimeSpan.FromSeconds(60);

    private readonly IEmailVerificationCodeRepository _codeRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly IEmailService _emailService;

    public EmailCodeService(
        IEmailVerificationCodeRepository codeRepository,
        IPasswordHasher passwordHasher,
        IEmailService emailService)
    {
        _codeRepository = codeRepository;
        _passwordHasher = passwordHasher;
        _emailService = emailService;
    }

    public async Task<EmailVerificationSentDto> SendAsync(string email)
    {
        var now = DateTime.UtcNow;
        var key = EmailVerificationCode.KeyOf(email);
        var previous = await _codeRepository.GetAsync(key);

        if (previous != null && previous.SentAt + ResendDelay > now)
        {
            return new EmailVerificationSentDto
            {
                Email = email,
                ResendAfterSeconds = (int)Math.Ceiling((previous.SentAt + ResendDelay - now).TotalSeconds)
            };
        }

        var sameWindow = previous != null && previous.WindowStartedAt > now.AddDays(-1);
        if (sameWindow && previous!.SendCount >= MaxSendsPerDay)
            throw new ArgumentException(Lang.Pick(
                "Email này đã nhận quá nhiều mã hôm nay. Vui lòng thử lại vào ngày mai.",
                "This email has received too many codes today. Please try again tomorrow."));

        var code = RandomNumberGenerator.GetInt32(1_000_000).ToString("D6");

        // Gửi trước, lưu sau: thư không đi được thì mã cũ vẫn dùng được và được xin lại ngay.
        if (!await _emailService.SendVerificationCodeEmailAsync(email, code, (int)Lifetime.TotalMinutes))
            throw new InvalidOperationException(Lang.Pick(
                "Chưa gửi được email. Vui lòng thử lại sau ít phút.",
                "Couldn't send the email. Please try again in a few minutes."));

        await _codeRepository.SaveAsync(new EmailVerificationCode
        {
            Email = key,
            CodeHash = _passwordHasher.Hash(code),
            ExpiresAt = now + Lifetime,
            SentAt = now,
            SendCount = sameWindow ? previous!.SendCount + 1 : 1,
            WindowStartedAt = sameWindow ? previous!.WindowStartedAt : now
        });

        return new EmailVerificationSentDto
        {
            Email = email,
            ResendAfterSeconds = (int)ResendDelay.TotalSeconds
        };
    }

    public async Task EnsureCorrectAsync(string email, string? code)
    {
        var key = EmailVerificationCode.KeyOf(email);
        var stored = await _codeRepository.GetAsync(key);

        if (stored == null || !await _codeRepository.TryUseAttemptAsync(key, MaxAttempts, DateTime.UtcNow))
            throw new ArgumentException(Lang.Pick(
                "Mã đã hết hạn hoặc nhập sai quá nhiều lần. Hãy xin mã mới.",
                "This code has expired or was entered wrong too many times. Please request a new one."));

        if (!_passwordHasher.Verify((code ?? string.Empty).Trim(), stored.CodeHash))
            throw new ArgumentException(Lang.Pick(
                "Mã không đúng. Hãy kiểm tra lại email mới nhất.",
                "Incorrect code. Please check the latest email."));
    }

    public Task ForgetAsync(string email) => _codeRepository.DeleteAsync(EmailVerificationCode.KeyOf(email));
}
