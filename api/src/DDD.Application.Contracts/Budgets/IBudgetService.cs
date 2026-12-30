namespace DDD.Budgets;

public interface IBudgetService
{
    /// <summary>Toàn bộ ngân sách của người dùng đang đăng nhập.</summary>
    Task<List<BudgetDto>> GetMineAsync();

    /// <summary>
    /// Ngân sách có kỳ chứa <paramref name="date"/>. <paramref name="walletId"/> lọc
    /// thêm theo ví: lấy ngân sách bó vào ví đó cùng ngân sách áp dụng cho mọi ví.
    /// </summary>
    Task<List<BudgetDto>> GetForDateAsync(DateTime date, Guid? walletId = null);

    Task<BudgetDto?> GetByIdAsync(Guid id);
    Task<BudgetDto> CreateAsync(CreateBudgetRequest request);
    Task<BudgetDto> UpdateAsync(Guid id, UpdateBudgetRequest request);
    Task DeleteAsync(Guid id);

    /// <summary>
    /// Sinh kỳ kế tiếp cho mọi ngân sách lặp lại của mọi khách hàng đã hết kỳ. Job nền
    /// (<c>PushNotificationSchedulerService</c>) gọi mỗi phút, giống cách
    /// <c>IRecurringRuleService.ProcessDueRulesInternalAsync</c> sinh giao dịch định kỳ —
    /// khác biệt là mỗi kỳ ở đây tự nó là một bản ghi <see cref="Budget"/> hoàn chỉnh,
    /// không cần một entity "mẫu" riêng.
    /// </summary>
    Task ProcessRecurringBudgetsInternalAsync();
}
