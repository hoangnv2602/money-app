using DDD.Exceptions;
using DDD.Localization;
using DDD.Wallets;

namespace DDD.Subscriptions;

public class PlanLimitService : IPlanLimitService
{
    private readonly ISubscriptionRepository _subscriptionRepository;
    private readonly IWalletRepository _walletRepository;

    public PlanLimitService(ISubscriptionRepository subscriptionRepository, IWalletRepository walletRepository)
    {
        _subscriptionRepository = subscriptionRepository;
        _walletRepository = walletRepository;
    }

    public async Task<PlanLimitsDto> GetAsync(Guid customerId)
    {
        var premium = await IsPremiumAsync(customerId);
        return new PlanLimitsDto
        {
            IsPremium = premium,
            MaxWallets = premium ? null : FreePlan.MaxWallets,
            CanCreateExpenseCategory = premium
        };
    }

    public async Task EnsureCanAddWalletAsync(Guid customerId)
    {
        if (await IsPremiumAsync(customerId)) return;

        if ((await _walletRepository.GetByCustomerIdAsync(customerId)).Count() >= FreePlan.MaxWallets)
            throw new PlanLimitReachedException(
                Lang.Pick(
                    $"Gói miễn phí tạo được tối đa {FreePlan.MaxWallets} ví. Cần gói Premium để tạo thêm.",
                    $"The free plan allows up to {FreePlan.MaxWallets} wallets. You need Premium to create more."));
    }

    public async Task EnsureCanAddExpenseCategoryAsync(Guid customerId)
    {
        if (!await IsPremiumAsync(customerId))
            throw new PlanLimitReachedException(Lang.Pick(
                "Gói miễn phí không tự tạo được danh mục chi. Cần gói Premium.",
                "You can't create expense categories on the free plan. You need Premium."));
    }

    private async Task<bool> IsPremiumAsync(Guid customerId)
    {
        var subscription = await _subscriptionRepository.GetActiveByCustomerIdAsync(
            customerId, SubscriptionPlanCategories.App);

        // Status không tự đổi khi hết hạn, phải tự xem EndDate.
        return subscription is not null && subscription.EndDate >= DateTime.UtcNow;
    }
}
