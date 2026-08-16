using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IBudgetRepository
{
    Task<Budget?> GetByIdAsync(Guid id);

    /// <summary>Toàn bộ ngân sách của một người dùng.</summary>
    Task<IEnumerable<Budget>> GetByCustomerIdAsync(Guid customerId);

    /// <summary>
    /// Ngân sách của một người dùng trong tháng. <paramref name="walletId"/> lọc thêm
    /// theo ví: chỉ lấy ngân sách bó vào ví đó cùng ngân sách áp dụng cho mọi ví.
    /// </summary>
    Task<IEnumerable<Budget>> GetByMonthYearAsync(Guid customerId, int month, int year, Guid? walletId = null);

    /// <summary>Tìm ngân sách trùng khoá nghiệp vụ, dùng để báo lỗi thay vì để DB ném unique violation.</summary>
    Task<Budget?> FindDuplicateAsync(
        Guid customerId, Guid? categoryId, Guid? walletId, string currency, int month, int year);

    Task<Budget> AddAsync(Budget budget);
    Task UpdateAsync(Budget budget);
    Task DeleteAsync(Guid id);
}
