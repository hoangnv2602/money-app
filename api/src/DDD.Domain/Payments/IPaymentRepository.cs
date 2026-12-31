using DDD.Subscriptions;

namespace DDD.Payments;

public interface IPaymentRepository
{
    Task<BankAccount?> GetBankAccountAsync();
    Task SaveBankAccountAsync(BankAccount account);

    Task<TransferOrder?> GetOrderAsync(Guid id);

    /// <summary>Đơn mới nhất chưa bị huỷ của khách.</summary>
    Task<TransferOrder?> GetLatestOrderAsync(Guid customerId);

    Task<(List<TransferOrder> Items, int Total)> GetOrdersAsync(
        int page, int pageSize, TransferOrderStatus? status, string? search);

    Task AddOrderAsync(TransferOrder order);

    /// <summary>
    /// Chuyển trạng thái nếu đơn còn đang ở một trong các trạng thái <paramref name="from"/>.
    /// False = người khác đã xử lý trước.
    /// </summary>
    Task<bool> TryMoveAsync(
        Guid id, TransferOrderStatus[] from, TransferOrderStatus to, DateTime at, Guid? adminId = null);

    /// <summary>
    /// Đánh dấu đã nhận tiền và mở gói trong cùng một giao dịch. False = đơn đã được xác nhận trước
    /// đó, không mở gói lần hai. Nhận cả đơn đã từ chối hoặc đã huỷ: tiền có thể về trễ, hoặc khách
    /// chuyển theo mã của đơn cũ.
    /// </summary>
    Task<bool> TryConfirmAsync(Guid id, Subscription subscription, DateTime at, Guid? adminId);
}
