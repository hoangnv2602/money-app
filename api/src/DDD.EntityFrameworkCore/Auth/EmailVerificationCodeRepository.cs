using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Auth;

public class EmailVerificationCodeRepository : IEmailVerificationCodeRepository
{
    private readonly AppDbContext _context;

    public EmailVerificationCodeRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<EmailVerificationCode?> GetAsync(string email) =>
        await _context.EmailVerificationCodes
            .AsNoTracking()
            .FirstOrDefaultAsync(c => c.Email == email);

    public async Task SaveAsync(EmailVerificationCode code)
    {
        var current = await _context.EmailVerificationCodes
            .FirstOrDefaultAsync(c => c.Email == code.Email);

        if (current == null)
            _context.EmailVerificationCodes.Add(code);
        else
            _context.Entry(current).CurrentValues.SetValues(code);

        await _context.SaveChangesAsync();

        // Người xin mã rồi bỏ dở không bao giờ có tài khoản; giữ email của họ mãi là thừa.
        var expired = code.SentAt.AddDays(-2);
        await _context.EmailVerificationCodes.Where(c => c.SentAt < expired).ExecuteDeleteAsync();
    }

    public async Task<bool> TryUseAttemptAsync(string email, int maxAttempts, DateTime now) =>
        await _context.EmailVerificationCodes
            .Where(c => c.Email == email && c.Attempts < maxAttempts && c.ExpiresAt > now)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.Attempts, c => c.Attempts + 1)) > 0;

    public async Task DeleteAsync(string email) =>
        await _context.EmailVerificationCodes
            .Where(c => c.Email == email)
            .ExecuteDeleteAsync();
}
