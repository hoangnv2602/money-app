using DDD.Auth;
using DDD.EntityFrameworkCore;
using DDD.WalletShares;
using Microsoft.EntityFrameworkCore;

namespace DDD.Customers;

public class CustomerRepository : ICustomerRepository
{
    private readonly AppDbContext _context;

    public CustomerRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Customer?> GetByIdAsync(Guid id)
    {
        return await _context.Customers
            .Include(c => c.Wallets)
            .FirstOrDefaultAsync(c => c.Id == id);
    }

    public async Task<Customer?> GetByEmailAsync(string email)
    {
        return await _context.Customers
            .FirstOrDefaultAsync(c => c.Email == email);
    }

    public async Task<Customer?> GetVerifiedByEmailAsync(string normalizedEmail) =>
        await _context.Customers
            .FirstOrDefaultAsync(c => c.EmailVerified && c.Email.ToLower() == normalizedEmail);

    public async Task<IReadOnlyDictionary<Guid, string>> GetNamesAsync(IReadOnlyCollection<Guid> ids) =>
        await _context.Customers
            .Where(c => ids.Contains(c.Id))
            .ToDictionaryAsync(c => c.Id, c => c.FullName);

    public async Task<List<Customer>> GetAllAsync(int page = 1, int pageSize = 10, string? search = null, string? status = null)
    {
        return await Filter(search, status)
            .OrderByDescending(c => c.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();
    }

    public async Task<int> GetTotalCountAsync(string? search = null, string? status = null)
    {
        return await Filter(search, status).CountAsync();
    }

    /// <summary>Danh sách và tổng số phải lọc giống hệt nhau, nếu không số trang sai.</summary>
    private IQueryable<Customer> Filter(string? search, string? status)
    {
        var query = _context.Customers.AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim().ToLower();
            query = query.Where(c => c.Email.ToLower().Contains(term)
                || c.FullName.ToLower().Contains(term)
                || (c.PhoneNumber != null && c.PhoneNumber.Contains(term)));
        }

        return status switch
        {
            "active" => query.Where(c => c.IsActive),
            "inactive" => query.Where(c => !c.IsActive),
            _ => query
        };
    }

    public async Task<Customer> AddAsync(Customer customer)
    {
        _context.Customers.Add(customer);
        await _context.SaveChangesAsync();
        return customer;
    }

    public async Task UpdateAsync(Customer customer)
    {
        _context.Customers.Update(customer);
        await _context.SaveChangesAsync();
    }

    /// <summary>Không qua UpdateAsync: nó đóng dấu sửa cả ví đi kèm, và mọi máy phải tải lại.</summary>
    public async Task<string?> GetTimeZoneAsync(Guid id) =>
        await _context.Customers.Where(c => c.Id == id).Select(c => c.TimeZone).FirstOrDefaultAsync();

    public async Task SetTimeZoneAsync(Guid id, string timeZone) =>
        await _context.Customers
            .Where(c => c.Id == id && c.TimeZone != timeZone)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.TimeZone, timeZone));

    public async Task<string?> GetLanguageAsync(Guid id) =>
        await _context.Customers.Where(c => c.Id == id).Select(c => c.Language).FirstOrDefaultAsync();

    public async Task SetLanguageAsync(Guid id, string language) =>
        await _context.Customers
            .Where(c => c.Id == id && c.Language != language)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.Language, language));

    public async Task MarkEmailVerifiedAsync(Guid id) =>
        await _context.Customers
            .Where(c => c.Id == id)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.EmailVerified, true));

    /// <summary>
    /// Xoá cứng khách hàng cùng mọi dữ liệu của họ, kể cả bản ghi đã xoá mềm.
    ///
    /// Phải xoá tay theo thứ tự thay vì trông vào cascade: giao dịch, ngân sách và lịch
    /// định kỳ trỏ tới danh mục bằng khoá ngoại Restrict, nên khách nào có danh mục riêng
    /// đang được dùng là Postgres từ chối xoá cả tài khoản.
    /// </summary>
    public async Task DeleteAsync(Guid id)
    {
        var strategy = _context.Database.CreateExecutionStrategy();

        await strategy.ExecuteAsync(async () =>
        {
            await using var transaction = await _context.Database.BeginTransactionAsync();

            var email = await _context.Customers
                .Where(c => c.Id == id)
                .Select(c => c.Email)
                .FirstOrDefaultAsync();
            if (email == null) return;

            await _context.Transactions.IgnoreQueryFilters()
                .Where(t => t.Wallet!.CustomerId == id).ExecuteDeleteAsync();
            await _context.RecurringRules.IgnoreQueryFilters()
                .Where(r => r.CustomerId == id).ExecuteDeleteAsync();
            await _context.Budgets.IgnoreQueryFilters()
                .Where(b => b.CustomerId == id).ExecuteDeleteAsync();

            // Danh mục con trước, cha sau: khoá ngoại tự tham chiếu cũng là Restrict.
            await _context.Categories.IgnoreQueryFilters()
                .Where(c => c.CustomerId == id && c.ParentCategoryId != null).ExecuteDeleteAsync();
            await _context.Categories.IgnoreQueryFilters()
                .Where(c => c.CustomerId == id).ExecuteDeleteAsync();

            // Vé đặt lại mật khẩu gắn theo email chứ không có khoá ngoại. Để sót thì ai
            // đăng ký lại cùng email có thể bị đổi mật khẩu bằng vé cũ.
            await _context.PasswordResetTokens
                .Where(t => t.Email == email && t.UserType == AccountType.Customer)
                .ExecuteDeleteAsync();

            var codeKey = EmailVerificationCode.KeyOf(email);
            await _context.EmailVerificationCodes
                .Where(c => c.Email == codeKey).ExecuteDeleteAsync();

            // Lời mời chưa trả lời chỉ gắn theo email, cùng lý do như trên: ai đăng ký lại
            // email này sẽ thấy lời mời vốn gửi cho người cũ.
            var invitedEmail = WalletShare.NormalizeEmail(email);
            await _context.WalletShares.IgnoreQueryFilters()
                .Where(s => s.InvitedEmail == invitedEmail).ExecuteDeleteAsync();

            // Phần còn lại (ví, nhắc nhở, gói, thiết bị, phiên) đi theo cascade.
            await _context.Customers.Where(c => c.Id == id).ExecuteDeleteAsync();

            await transaction.CommitAsync();
        });
    }
}
