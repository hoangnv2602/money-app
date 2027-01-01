namespace DDD.BankLinks;

public interface IBankLinkService
{
    Task<List<BankLinkDto>> GetMineAsync();

    /// <summary>Liên kết ví, hoặc đổi khoá nếu ví đã liên kết. Khoá cũ hết dùng được ngay.</summary>
    /// <exception cref="ArgumentException">Ví không dùng VND.</exception>
    /// <exception cref="DDD.Exceptions.PlanLimitReachedException">Gói miễn phí.</exception>
    Task<BankLinkDto> ConnectAsync(Guid walletId);

    Task DisconnectAsync(Guid walletId);

    Task<List<BankTransactionDto>> GetPendingAsync();

    /// <summary>Khoản này đã ghi vào sổ hoặc không cần ghi.</summary>
    Task MarkHandledAsync(Guid id);

    /// <summary>SePay gọi, không có người đăng nhập: <paramref name="authorization"/> là thứ duy nhất chứng minh danh tính.</summary>
    /// <exception cref="UnauthorizedAccessException">Khoá sai hoặc đã huỷ.</exception>
    Task ReceiveInternalAsync(string? authorization, SepayWebhookRequest request);
}
