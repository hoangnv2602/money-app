using DDD.Application.Contracts.Common;
using DDD.Application.Contracts.Transaction;

namespace DDD.Application.Transaction;

public interface ITransactionService
{
    Task<PagedResult<TransactionDto>> GetByWalletIdAsync(Guid walletId, int page = 1, int pageSize = 50);

    Task<PagedResult<TransactionDto>> GetByDateRangeAsync(
        Guid walletId, DateTime startDate, DateTime endDate, int page = 1, int pageSize = 50);

    /// <summary>
    /// Sổ giao dịch của người đang đăng nhập. walletId null = mọi ví.
    /// </summary>
    Task<PagedResult<TransactionDto>> GetMineAsync(
        Guid? walletId, DateTime? startDate, DateTime? endDate, int page = 1, int pageSize = 50);

    /// <summary>
    /// Tổng thu/chi của một phạm vi tuỳ ý. Ngày để null = toàn bộ lịch sử.
    /// </summary>
    Task<TransactionTotalsDto> GetTotalsAsync(
        Guid? walletId, DateTime? startDate, DateTime? endDate);

    /// <summary>
    /// Số liệu tổng quan trong tháng. walletId null = gộp mọi ví của người đang đăng nhập.
    /// </summary>
    Task<TransactionOverviewDto> GetOverviewAsync(int month, int year, Guid? walletId = null);

    Task<TransactionDto?> GetByIdAsync(Guid id);
    Task<TransactionDto> CreateAsync(CreateTransactionRequest request);

    /// <summary>Chuyển tiền giữa hai ví của cùng người dùng — ghi hai vế đối ứng.</summary>
    Task<TransferDto> CreateTransferAsync(CreateTransferRequest request);

    Task<TransactionDto> UpdateAsync(Guid id, UpdateTransactionRequest request);
    Task DeleteAsync(Guid id);
}
