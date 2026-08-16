using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface ICategoryRepository
{
    Task<Category?> GetByIdAsync(Guid id);

    /// <summary>
    /// Danh mục nhìn thấy được bởi một người dùng: danh mục hệ thống cộng danh mục
    /// người đó tự tạo. <paramref name="customerId"/> null (admin) thì trả về tất cả.
    /// </summary>
    Task<IEnumerable<Category>> GetVisibleAsync(Guid? customerId);

    Task<IEnumerable<Category>> GetByGroupIdAsync(Guid groupId, Guid? customerId);
    Task<IEnumerable<Category>> GetByTransactionTypeAsync(TransactionType transactionType, Guid? customerId);
    Task<Category> AddAsync(Category category);
    Task UpdateAsync(Category category);
    Task DeleteAsync(Guid id);

    /// <summary>Danh mục đã được dùng ở giao dịch nào chưa — xoá sẽ làm hỏng lịch sử.</summary>
    Task<bool> IsInUseAsync(Guid categoryId);
}
