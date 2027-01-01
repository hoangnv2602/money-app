using DDD.Budgets;
using DDD.Categories;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.Sync;

/// <summary>
/// Đọc thay đổi cho đồng bộ delta.
///
/// Khác mọi repository còn lại ở một điểm: các hàm ở đây **phải** trả cả bản ghi đã xoá
/// mềm, vì client cần biết bản ghi nào đã biến mất để xoá theo.
///
/// <c>limit</c> là trần mềm: các bản ghi cùng mốc với bản ghi cuối luôn được trả đủ.
/// </summary>
public interface ISyncRepository
{
    Task<IReadOnlyList<Wallet>> GetChangedWalletsAsync(Guid customerId, DateTime? since, int limit);
    Task<IReadOnlyList<Transaction>> GetChangedTransactionsAsync(Guid customerId, DateTime? since, int limit);
    Task<IReadOnlyList<Category>> GetChangedCategoriesAsync(Guid customerId, DateTime? since, int limit);
    Task<IReadOnlyList<Budget>> GetChangedBudgetsAsync(Guid customerId, DateTime? since, int limit);
}
