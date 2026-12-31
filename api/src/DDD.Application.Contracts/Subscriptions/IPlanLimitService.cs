namespace DDD.Subscriptions;

public interface IPlanLimitService
{
    Task<PlanLimitsDto> GetAsync(Guid customerId);

    /// <exception cref="DDD.Exceptions.PlanLimitReachedException">Đã đủ số ví của gói miễn phí.</exception>
    Task EnsureCanAddWalletAsync(Guid customerId);

    /// <exception cref="DDD.Exceptions.PlanLimitReachedException">Gói miễn phí không tự tạo được danh mục chi.</exception>
    Task EnsureCanAddExpenseCategoryAsync(Guid customerId);
}
