namespace DDD.Subscriptions;

public interface IStorePurchaseRepository
{
    Task<StorePurchase?> GetByTokenAsync(string purchaseToken);
    Task<List<StorePurchase>> GetDueAsync(DateTime now, int take, CancellationToken cancellationToken = default);

    /// <summary>Ghi lần mua cùng các kỳ gói đi kèm trong một lần lưu.</summary>
    Task SaveAsync(StorePurchase purchase);
}
