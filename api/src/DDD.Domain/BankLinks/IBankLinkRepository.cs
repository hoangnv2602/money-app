namespace DDD.BankLinks;

public interface IBankLinkRepository
{
    Task<BankLink?> GetByWalletIdAsync(Guid walletId);
    Task<BankLink?> GetByKeyHashAsync(string keyHash);
    Task<IReadOnlyList<BankLink>> GetByCustomerIdAsync(Guid customerId);
    Task AddAsync(BankLink link);
    Task UpdateAsync(BankLink link);

    /// <summary>Xoá cả các biến động chờ xem của ví đó; giao dịch đã ghi vào sổ vẫn còn.</summary>
    Task DeleteAsync(BankLink link);

    /// <summary>False là khoản này đã nhận rồi.</summary>
    Task<bool> AddTransactionAsync(BankLink link, BankTransaction transaction);

    Task<IReadOnlyList<BankTransaction>> GetPendingAsync(Guid customerId, int limit);
    Task<BankTransaction?> GetTransactionAsync(Guid id);
    Task MarkHandledAsync(Guid id);
}
