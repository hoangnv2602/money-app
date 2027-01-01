namespace DDD.Assistant;

public interface IAiUsageRepository
{
    Task<int> GetAsync(Guid customerId, DateOnly day, AiFeature feature);

    /// <summary>Lấy một lượt. False là đã hết; hai lượt gọi cùng lúc cũng không vượt được <paramref name="limit"/>.</summary>
    Task<bool> TryTakeAsync(Guid customerId, DateOnly day, AiFeature feature, int limit);
}
