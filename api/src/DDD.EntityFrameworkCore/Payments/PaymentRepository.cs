using DDD.EntityFrameworkCore;
using DDD.Subscriptions;
using Microsoft.EntityFrameworkCore;

namespace DDD.Payments;

public class PaymentRepository : IPaymentRepository
{
    private readonly AppDbContext _context;

    public PaymentRepository(AppDbContext context)
    {
        _context = context;
    }

    public Task<BankAccount?> GetBankAccountAsync() =>
        _context.BankAccounts.AsNoTracking().FirstOrDefaultAsync(a => a.Id == BankAccount.SingletonId);

    public async Task SaveBankAccountAsync(BankAccount account)
    {
        var existing = await _context.BankAccounts.FirstOrDefaultAsync(a => a.Id == BankAccount.SingletonId);
        if (existing == null) _context.BankAccounts.Add(account);
        else _context.Entry(existing).CurrentValues.SetValues(account);
        await _context.SaveChangesAsync();
    }

    // Không theo dõi: trạng thái đổi bằng ExecuteUpdate, bản đang theo dõi sẽ giữ giá trị cũ.
    private IQueryable<TransferOrder> Orders => _context.TransferOrders
        .AsNoTracking()
        .Include(o => o.SubscriptionPlan)
        .Include(o => o.Customer);

    public Task<TransferOrder?> GetOrderAsync(Guid id) => Orders.FirstOrDefaultAsync(o => o.Id == id);

    public Task<TransferOrder?> GetLatestOrderAsync(Guid customerId) => Orders
        .Where(o => o.CustomerId == customerId && o.Status != TransferOrderStatus.Cancelled)
        .OrderByDescending(o => o.CreatedAt)
        .FirstOrDefaultAsync();

    public async Task<(List<TransferOrder> Items, int Total)> GetOrdersAsync(
        int page, int pageSize, TransferOrderStatus? status, string? search)
    {
        var query = Orders;
        if (status.HasValue) query = query.Where(o => o.Status == status);

        if (!string.IsNullOrEmpty(search))
        {
            var text = search.ToLower();
            // Quản trị dán cả nội dung chuyển khoản từ sao kê, trong đó mã chỉ là một phần.
            query = query.Where(o =>
                o.Code.ToLower().Contains(text) || text.Contains(o.Code.ToLower()) ||
                o.Customer!.Email.ToLower().Contains(text) || o.Customer.FullName.ToLower().Contains(text));
        }

        var total = await query.CountAsync();
        var items = await query
            // Đơn khách báo đã chuyển là việc phải làm, luôn nằm trên cùng.
            .OrderByDescending(o => o.Status == TransferOrderStatus.Reported)
            .ThenByDescending(o => o.CreatedAt)
            .ThenBy(o => o.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();
        return (items, total);
    }

    public async Task AddOrderAsync(TransferOrder order)
    {
        _context.TransferOrders.Add(order);
        await _context.SaveChangesAsync();
        _context.Entry(order).State = EntityState.Detached;
    }

    public async Task<bool> TryMoveAsync(
        Guid id, TransferOrderStatus[] from, TransferOrderStatus to, DateTime at, Guid? adminId = null)
    {
        var query = _context.TransferOrders.Where(o => o.Id == id && from.Contains(o.Status));

        var moved = to == TransferOrderStatus.Reported
            ? await query.ExecuteUpdateAsync(s => s.SetProperty(o => o.Status, to).SetProperty(o => o.ReportedAt, at))
            : await query.ExecuteUpdateAsync(s => s
                .SetProperty(o => o.Status, to)
                .SetProperty(o => o.ProcessedAt, at)
                .SetProperty(o => o.ProcessedBy, adminId));
        return moved > 0;
    }

    public Task<bool> TryConfirmAsync(Guid id, Subscription subscription, DateTime at, Guid? adminId) =>
        // Kết nối có bật tự thử lại, nên giao dịch tự mở phải nằm trong execution strategy.
        _context.Database.CreateExecutionStrategy().ExecuteAsync(async () =>
        {
            await using var transaction = await _context.Database.BeginTransactionAsync();

            // Điều kiện nằm ngay trong câu UPDATE: hai quản trị bấm cùng lúc thì chỉ một người mở được gói.
            var moved = await _context.TransferOrders
                .Where(o => o.Id == id && o.Status != TransferOrderStatus.Paid)
                .ExecuteUpdateAsync(s => s
                    .SetProperty(o => o.Status, TransferOrderStatus.Paid)
                    .SetProperty(o => o.ProcessedAt, at)
                    .SetProperty(o => o.ProcessedBy, adminId));
            if (moved == 0) return false;

            _context.Subscriptions.Add(subscription);
            await _context.SaveChangesAsync();
            await transaction.CommitAsync();
            return true;
        });
}
