using DDD.Transactions;

namespace DDD.Categories;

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

    /// <summary>
    /// Chuyển mọi thứ đang trỏ tới <paramref name="source"/> sang <paramref name="target"/> rồi
    /// xoá <paramref name="source"/>. Trọn vẹn hoặc không gì cả.
    /// </summary>
    Task MergeAsync(Category source, Category target);

    /// <summary>Đang được giao dịch, ngân sách hay lịch định kỳ nào dùng — xoá thì chúng mất tên danh mục.</summary>
    Task<bool> IsInUseAsync(Guid categoryId);

    /// <summary>Có danh mục con nào chưa — chặn xoá hoặc biến thành con của nơi khác.</summary>
    Task<bool> HasChildrenAsync(Guid categoryId);

    /// <summary>Số giao dịch của từng danh mục trong các ví của một người.</summary>
    Task<IReadOnlyDictionary<Guid, int>> GetUsageAsync(Guid customerId);
}
