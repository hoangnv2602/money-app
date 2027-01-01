using DDD.Common;

namespace DDD.Transactions;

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
    Task<TransactionOverviewDto> GetOverviewAsync(
        int? month = null, int? year = null, Guid? walletId = null, int monthStartDay = 1);

    /// <summary>Mọi giao dịch trong phạm vi, không phân trang. Hai mốc ngày tính cả hai đầu.</summary>
    Task<List<TransactionDto>> ExportAsync(Guid? walletId, DateTime? startDate, DateTime? endDate);

    /// <summary>
    /// Ghi nhiều giao dịch từ một file, vào ví của chính mình. Hỏng một khoản là không khoản nào được ghi;
    /// gửi lại cùng mã thì khoản đã ghi được bỏ qua. Trả về số khoản vừa ghi.
    /// </summary>
    /// <exception cref="ArgumentException">Trống, quá nhiều khoản, hoặc có khoản không hợp lệ.</exception>
    Task<int> ImportAsync(IReadOnlyList<CreateTransactionRequest> requests);

    /// <summary>Xoá những khoản vừa nhập từ file. Trả về số khoản đã xoá.</summary>
    Task<int> UndoImportAsync(IReadOnlyCollection<Guid> ids);

    /// <exception cref="ArgumentException">Khoảng tiền hoặc khoảng ngày bị ngược, loại không hợp lệ.</exception>
    Task<PagedResult<TransactionDto>> SearchAsync(
        SearchTransactionsRequest request, int page = 1, int pageSize = 50);

    /// <summary>Tổng của toàn bộ kết quả tìm, tách theo loại tiền.</summary>
    Task<TransactionSearchTotalsDto> GetSearchTotalsAsync(SearchTransactionsRequest request);

    /// <summary>Thu chi từng ngày và số dư cuối ngày trong tháng. walletId null = gộp mọi ví của mình.</summary>
    Task<TransactionCalendarDto> GetCalendarAsync(int month, int year, Guid? walletId = null);

    /// <summary>Còn nợ nhau bao nhiêu với từng người, tính từ các khoản vay/nợ có ghi tên.</summary>
    Task<DebtBookDto> GetDebtBookAsync();

    /// <summary>Các khoản vay/nợ với một người. Tên trống = những khoản chưa ghi tên.</summary>
    Task<List<TransactionDto>> GetDebtTransactionsAsync(string? name, string? currency);

    /// <summary>Đổi tên một người ở mọi khoản vay/nợ, đủ các loại tiền. Trùng tên người khác là gộp hai người.</summary>
    /// <returns>Số khoản đã đổi.</returns>
    /// <exception cref="ArgumentException">Thiếu tên hoặc tên quá dài.</exception>
    /// <exception cref="KeyNotFoundException">Không có khoản nào mang tên này.</exception>
    Task<int> RenameDebtPersonAsync(RenameDebtPersonRequest request);

    Task<TransactionDto?> GetByIdAsync(Guid id);
    Task<TransactionDto> CreateAsync(CreateTransactionRequest request);

    /// <summary>Chuyển tiền giữa hai ví của cùng người dùng — ghi hai vế đối ứng.</summary>
    Task<TransferDto> CreateTransferAsync(CreateTransferRequest request);

    Task<TransactionDto> UpdateAsync(Guid id, UpdateTransactionRequest request);
    Task DeleteAsync(Guid id);

    /// <exception cref="ArgumentException">Khoảng ngày không hợp lệ.</exception>
    Task<ReportDto> GetReportAsync(ReportRequest request);

    /// <summary>Thu chi của nhiều kỳ liên tiếp, để vẽ biểu đồ.</summary>
    /// <exception cref="ArgumentException">Quá nhiều kỳ, hoặc các mốc không tăng dần.</exception>
    Task<CashFlowDto> GetCashFlowAsync(CashFlowRequest request);
}
