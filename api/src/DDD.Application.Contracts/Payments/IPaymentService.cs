using DDD.Common;

namespace DDD.Payments;

public interface IPaymentService
{
    Task<TransferInfoDto> GetTransferInfoAsync(Guid customerId);

    /// <exception cref="InvalidOperationException">Chưa mở bán, gói không bán, hoặc đang có đơn chờ xác nhận.</exception>
    Task<TransferOrderDto> CreateOrderAsync(Guid customerId, CreateTransferOrderRequest request);

    Task<TransferOrderDto> ReportTransferredAsync(Guid customerId, Guid orderId);

    Task<BankAccountDto> GetBankAccountAsync();
    Task<BankAccountDto> UpdateBankAccountAsync(UpdateBankAccountRequest request);
    Task<PagedResult<TransferOrderDto>> GetOrdersAsync(int page, int pageSize, int? status, string? search);

    /// <summary>Đã thấy tiền về: mở gói cho khách, cộng nối tiếp nếu gói cũ còn hạn.</summary>
    Task<TransferOrderDto> ConfirmAsync(Guid orderId);

    Task<TransferOrderDto> RejectAsync(Guid orderId);
}
