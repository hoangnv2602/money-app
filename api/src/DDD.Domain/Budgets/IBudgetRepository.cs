namespace DDD.Budgets;

public interface IBudgetRepository
{
    Task<Budget?> GetByIdAsync(Guid id);

    /// <summary>Toàn bộ ngân sách của một người dùng.</summary>
    Task<IEnumerable<Budget>> GetByCustomerIdAsync(Guid customerId);

    /// <summary>
    /// Ngân sách của một người dùng có kỳ chứa <paramref name="date"/> (StartDate &lt;=
    /// date &lt;= EndDate). <paramref name="walletId"/> lọc thêm theo ví: chỉ lấy ngân sách
    /// bó vào ví đó cùng ngân sách áp dụng cho mọi ví.
    /// </summary>
    Task<IEnumerable<Budget>> GetActiveForDateAsync(Guid customerId, DateTime date, Guid? walletId = null);

    /// <summary>
    /// Tìm một ngân sách khác trùng phạm vi với <paramref name="scope"/> (xem
    /// <see cref="Budget.SharesScopeWith"/>) và có kỳ trùng lấp với
    /// [<paramref name="startDate"/>, <paramref name="endDate"/>] — dùng để báo lỗi rõ
    /// ràng trước khi tạo, thay vì cho phép hai ngân sách chồng kỳ lên nhau.
    /// </summary>
    Task<Budget?> FindOverlappingAsync(Budget scope, DateTime startDate, DateTime endDate);

    /// <summary>
    /// Ngân sách lặp lại có kỳ kết thúc trước <paramref name="horizon"/> nhưng chưa sinh
    /// kỳ kế tiếp — job nền đọc danh sách này (mọi khách hàng) để tạo kỳ mới.
    /// </summary>
    Task<IEnumerable<Budget>> GetDueForRecurrenceAsync(DateTime horizon);

    Task<Budget> AddAsync(Budget budget);

    /// <summary>
    /// Như <see cref="AddAsync"/> nhưng trả false thay vì ném lỗi khi DB báo đã có ngân
    /// sách cùng phạm vi, cùng ngày bắt đầu — dành cho job nền chạy song song.
    /// </summary>
    Task<bool> TryAddAsync(Budget budget);
    Task UpdateAsync(Budget budget);

    /// <summary>
    /// Đổi mức đã cảnh báo, chỉ khi nó vẫn đang là <paramref name="from"/>. Trả false khi
    /// một instance khác vừa đổi trước, để hai bên không cùng gửi một cảnh báo.
    /// </summary>
    Task<bool> TrySetAlertedLevelAsync(Guid id, BudgetAlertLevel from, BudgetAlertLevel to);

    Task DeleteAsync(Guid id);
}
