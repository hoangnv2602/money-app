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

    public async Task<EmailVerificationCode?> GetAsync(Guid customerId) =>
        await _context.EmailVerificationCodes
            .AsNoTracking()
            .FirstOrDefaultAsync(c => c.CustomerId == customerId);

    public async Task SaveAsync(EmailVerificationCode code)
    {
        var current = await _context.EmailVerificationCodes
            .FirstOrDefaultAsync(c => c.CustomerId == code.CustomerId);

        if (current == null)
            _context.EmailVerificationCodes.Add(code);
        else
            _context.Entry(current).CurrentValues.SetValues(code);

        await _context.SaveChangesAsync();
    }

    public async Task<bool> TryUseAttemptAsync(Guid customerId, int maxAttempts, DateTime now) =>
        await _context.EmailVerificationCodes
            .Where(c => c.CustomerId == customerId && c.Attempts < maxAttempts && c.ExpiresAt > now)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.Attempts, c => c.Attempts + 1)) > 0;

    public async Task DeleteAsync(Guid customerId) =>
        await _context.EmailVerificationCodes
            .Where(c => c.CustomerId == customerId)
            .ExecuteDeleteAsync();
}
