using DDD.Common;
using DDD.Budgets;

namespace DDD.Transactions;

/// <param name="Amount">Tổng chi của danh mục trong kỳ.</param>
/// <summary>
/// Tổng của một phạm vi. Hai vế chuyển ví tách riêng chứ không gộp vào thu/chi: chuyển
/// tiền giữa hai ví của cùng một người không phải thu nhập cũng không phải chi tiêu,
/// nhưng sổ giao dịch vẫn hiện chúng nên phần tóm tắt phải nói ra được.
/// </summary>
public record TransactionTotalsRow(
    decimal Income,
    decimal Expense,
    decimal TransferIn,
    decimal TransferOut,
    decimal AdjustmentIncrease,
    decimal AdjustmentDecrease,
    decimal ExcludedIncome,
    decimal ExcludedExpense,
    int Count);

public record CategorySpendingRow(
    Guid CategoryId, string CategoryName, string? Icon, string? Color, decimal Amount);

public interface ITransactionRepository
{
    Task<Transaction?> GetByIdAsync(Guid id);

    /// <summary>Giao dịch của một ví, mới nhất trước, có phân trang.</summary>
    Task<(IEnumerable<Transaction> items, int total)> GetByWalletIdAsync(
        Guid walletId, int page = 1, int pageSize = 50);

    Task<(IEnumerable<Transaction> items, int total)> GetByDateRangeAsync(
        Guid walletId, DateTime startDate, DateTime endDate, int page = 1, int pageSize = 50);

    Task<(IEnumerable<Transaction> items, int total)> GetAllAsync(int page = 1, int pageSize = 10, string? search = null);

    /// <summary>
    /// Giao dịch của một người dùng, gộp mọi ví. <paramref name="walletId"/> null nghĩa là
    /// không lọc theo ví — đây là dữ liệu cho màn hình "sổ giao dịch".
    /// </summary>
    Task<(IEnumerable<Transaction> items, int total)> GetByCustomerAsync(
        Guid customerId,
        Guid? walletId,
        DateTime? startDate,
        DateTime? endDate,
        int page = 1,
        int pageSize = 50);

    /// <summary>
    /// Tổng phát sinh của ví tới hết hôm nay — chưa gồm số dư ban đầu của ví. Khoản ghi trước
    /// cho ngày sau chưa làm tiền rời khỏi ví.
    /// </summary>
    Task<decimal> GetNetAmountByWalletIdAsync(Guid walletId, DayZone zone);

    /// <summary>Như <see cref="GetNetAmountByWalletIdAsync"/> cho nhiều ví cùng lúc, tránh N+1.</summary>
    Task<IReadOnlyDictionary<Guid, decimal>> GetNetAmountByWalletIdsAsync(IEnumerable<Guid> walletIds, DayZone zone);

    /// <summary>Những ví của khách này có khoản do người khác ghi.</summary>
    Task<IReadOnlySet<Guid>> GetWalletIdsWithOtherRecordersAsync(Guid ownerId);

    /// <summary>
    /// Tổng đã chi trong kỳ của ngân sách. Bỏ qua hai vế chuyển tiền vì chúng không phải chi
    /// tiêu thật, và chỉ cộng giao dịch của ví cùng loại tiền — cộng 40 USD vào hạn mức VND
    /// là số vô nghĩa.
    /// </summary>
    Task<decimal> GetSpentAmountAsync(Budget budget, DayZone zone);

    /// <summary>Tổng đã chi của mọi ngân sách theo đúng kỳ riêng của từng cái, trả về theo BudgetId.</summary>
    Task<IReadOnlyDictionary<Guid, decimal>> GetSpentAmountsAsync(IEnumerable<Budget> budgets, DayZone zone);

    /// <summary>
    /// Giao dịch đã sinh cho đúng một mốc của quy tắc định kỳ — job dùng để biết kỳ này
    /// đã chạy hay chưa.
    /// </summary>
    Task<Transaction?> GetByRecurringRuleOccurrenceAsync(Guid recurringRuleId, DateTime occurrence);

    /// <summary>
    /// Tổng thu và tổng chi trong tháng của mọi ví cùng loại tiền, gồm cả vay/nợ. Hai vế chuyển tiền
    /// bị loại vì chúng chỉ dịch chuyển tiền trong nội bộ người dùng.
    /// </summary>
    Task<(decimal income, decimal expense)> GetMonthlyTotalsAsync(
        Guid customerId, FinancialMonth month, DayZone zone, string currency, Guid? walletId = null);

    /// <summary>
    /// Tổng thu/chi và số lượng giao dịch của một phạm vi tuỳ ý. Ngày để null nghĩa là
    /// không giới hạn thời gian — dùng cho màn hình xem toàn bộ lịch sử của một ví.
    /// </summary>
    Task<TransactionTotalsRow> GetTotalsAsync(
        Guid customerId, Guid? walletId, DateTime? startDate, DateTime? endDate, string currency);

    /// <summary>Các danh mục chi nhiều nhất trong tháng, giảm dần. Danh mục con gộp vào cha.</summary>
    Task<IReadOnlyList<CategorySpendingRow>> GetTopSpendingAsync(
        Guid customerId, FinancialMonth month, DayZone zone, string currency, int take, Guid? walletId = null);

    /// <summary>
    /// Mọi giao dịch trong phạm vi, mới nhất trước, không phân trang. Chỉ đọc. Dùng để xuất file và dò
    /// khoản trùng khi nhập file.
    /// </summary>
    Task<IReadOnlyList<Transaction>> GetAllAsync(
        Guid customerId, Guid? walletId, DateTime? startDate, DateTime? endDate);

    /// <summary>Ghi nhiều giao dịch trong một lần lưu: hỏng một khoản là không khoản nào được ghi.</summary>
    Task AddRangeAsync(IReadOnlyCollection<Transaction> transactions);

    /// <summary>Những mã đã có trong sổ của bất kỳ ai, kể cả giao dịch đã xoá.</summary>
    Task<IReadOnlySet<Guid>> GetExistingIdsAsync(IReadOnlyCollection<Guid> ids);

    /// <summary>Xoá mềm các giao dịch thường trong ví của khách hàng này. Trả về số khoản đã xoá.</summary>
    Task<int> DeleteRangeAsync(Guid customerId, IReadOnlyCollection<Guid> ids);

    /// <summary>Giao dịch mới nhất đã diễn ra, ở mọi ví của một người dùng.</summary>
    Task<IEnumerable<Transaction>> GetRecentByCustomerAsync(
        Guid customerId, int take, Guid? walletId = null);

    /// <summary>
    /// Chủ của những ví có giao dịch vừa ghi, sửa, xoá, hoặc ghi trước mà nay mới tới ngày,
    /// tính từ <paramref name="since"/> — tức những người có số đã tiêu có thể vừa đổi.
    /// </summary>
    Task<IReadOnlyList<Guid>> GetOwnersWithChangesSinceAsync(DateTime since);

    /// <summary>Mới nhất trước.</summary>
    Task<(IEnumerable<Transaction> items, int total)> SearchAsync(
        TransactionSearchFilter filter, int page, int pageSize);

    /// <summary>Tổng của toàn bộ kết quả tìm, không chỉ trang đang xem.</summary>
    Task<IReadOnlyList<CashFlowRow>> GetSearchTotalsAsync(TransactionSearchFilter filter);

    /// <summary>Phát sinh từng ngày theo <paramref name="zone"/>, từ <paramref name="from"/> tới trước <paramref name="before"/>.</summary>
    Task<IReadOnlyList<DailyFlowRow>> GetDailyFlowAsync(
        Guid customerId, Guid? walletId, DateTime from, DateTime before, DayZone zone);

    /// <summary>Tổng phát sinh trước một mốc, chưa gồm số dư ban đầu của ví.</summary>
    Task<decimal> GetNetBeforeAsync(Guid customerId, Guid? walletId, string currency, DateTime before);

    /// <summary>Khoản vay/nợ đã diễn ra ở các ví của chính người này, không gồm ví được chia sẻ.</summary>
    Task<IReadOnlyList<DebtRow>> GetDebtRowsAsync(Guid customerId, DateTime now);

    /// <summary>Mọi khoản vay/nợ, kể cả khoản ghi trước cho ngày sau. Mới nhất trước.</summary>
    Task<IReadOnlyList<Transaction>> GetDebtTransactionsAsync(Guid customerId);

    /// <summary>Lưu nhiều giao dịch trong một lần: hoặc đổi hết, hoặc không đổi gì.</summary>
    Task UpdateManyAsync(IReadOnlyCollection<Transaction> transactions);

    Task<Transaction> AddAsync(Transaction transaction);

    /// <summary>Ghi cả hai vế của một lần chuyển tiền trong cùng một transaction DB.</summary>
    Task AddTransferAsync(Transaction outgoing, Transaction incoming);

    Task UpdateAsync(Transaction transaction);

    /// <summary>
    /// Xoá giao dịch. Nếu là một vế chuyển tiền thì xoá luôn vế còn lại —
    /// để lại một nửa sẽ làm sai số dư của ví bên kia.
    /// </summary>
    Task DeleteAsync(Guid id);

    /// <summary>Đóng dấu <c>UpdatedAt</c> để máy khác biết mà tải ảnh mới.</summary>
    Task AddPhotoAsync(Guid id, Guid photoId);

    Task RemovePhotoAsync(Guid id, Guid photoId);

    /// <summary>Ảnh của những giao dịch còn sống trong danh sách đưa vào.</summary>
    Task<IReadOnlyDictionary<Guid, List<Guid>>> GetPhotoIdsAsync(IEnumerable<Guid> transactionIds);

    /// <summary>Thu chi đã xảy ra trong khoảng, gom theo danh mục và người ghi. Cùng luật với tổng quan tháng.</summary>
    Task<IReadOnlyList<ReportRow>> GetReportRowsAsync(
        Guid customerId, string currency, DateTime from, DateTime before, Guid? walletId, Guid? categoryId);

    /// <summary>Như <see cref="GetReportRowsAsync"/> nhưng gom theo ngày.</summary>
    Task<IReadOnlyList<DailyCashFlowRow>> GetCashFlowAsync(
        Guid customerId, string currency, DateTime from, DateTime before, DayZone zone, Guid? walletId, Guid? categoryId);

    /// <summary>Tổng phát sinh của các ví trước một mốc, chưa gồm số dư ban đầu. Các ví phải cùng loại tiền.</summary>
    Task<decimal> GetNetBeforeAsync(IReadOnlyCollection<Guid> walletIds, DateTime before);
}
