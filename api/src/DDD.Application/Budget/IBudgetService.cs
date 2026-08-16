using DDD.Application.Contracts.Budget;

namespace DDD.Application.Budget;

public interface IBudgetService
{
    /// <summary>Toàn bộ ngân sách của người dùng đang đăng nhập.</summary>
    Task<List<BudgetDto>> GetMineAsync();

    /// <summary>
    /// Ngân sách của một tháng. <paramref name="walletId"/> lọc thêm theo ví:
    /// lấy ngân sách bó vào ví đó cùng ngân sách áp dụng cho mọi ví.
    /// </summary>
    Task<List<BudgetDto>> GetByMonthYearAsync(int month, int year, Guid? walletId = null);

    Task<BudgetDto?> GetByIdAsync(Guid id);
    Task<BudgetDto> CreateAsync(CreateBudgetRequest request);
    Task<BudgetDto> UpdateAsync(Guid id, UpdateBudgetRequest request);
    Task DeleteAsync(Guid id);
}
