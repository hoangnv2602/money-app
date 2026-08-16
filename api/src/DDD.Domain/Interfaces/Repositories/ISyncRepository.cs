using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

/// <summary>
/// Đọc thay đổi cho đồng bộ delta.
///
/// Khác mọi repository còn lại ở một điểm: các hàm ở đây **phải** trả cả bản ghi đã xoá
/// mềm, vì client cần biết bản ghi nào đã biến mất để xoá theo.
/// </summary>
public interface ISyncRepository
{
    Task<IReadOnlyList<Wallet>> GetChangedWalletsAsync(Guid customerId, DateTime? since, int limit);
    Task<IReadOnlyList<Transaction>> GetChangedTransactionsAsync(Guid customerId, DateTime? since, int limit);
    Task<IReadOnlyList<Category>> GetChangedCategoriesAsync(Guid customerId, DateTime? since, int limit);
    Task<IReadOnlyList<Budget>> GetChangedBudgetsAsync(Guid customerId, DateTime? since, int limit);
}
