namespace DDD.Wallets;

public interface IWalletRepository
{
    Task<Wallet?> GetByIdAsync(Guid id);
    Task<IEnumerable<Wallet>> GetByCustomerIdAsync(Guid customerId);
    Task<Wallet?> GetDefaultAsync(Guid customerId);

    /// <summary>Tiền của ví mặc định, không có thì của ví lâu nhất. Null khi chưa có ví nào.</summary>
    Task<string?> GetMainCurrencyAsync(Guid customerId);
    Task<Wallet> AddAsync(Wallet wallet);
    Task UpdateAsync(Wallet wallet);
    Task DeleteAsync(Guid id);

    /// <summary>Tắt các giao dịch định kỳ của ví, để ví đã lưu trữ không tự phát sinh thêm.</summary>
    Task DisableRecurringRulesAsync(Guid id);

    /// <summary>Ví tín dụng đang dùng và có đặt ngày trả nợ.</summary>
    Task<IReadOnlyList<Wallet>> GetCreditWalletsWithDueDayAsync();

    /// <summary>Đánh dấu đã báo hạn trả này; false nếu lượt khác vừa đánh dấu trước.</summary>
    Task<bool> TryMarkCreditDueNotifiedAsync(Guid id, DateOnly dueDate);
}
