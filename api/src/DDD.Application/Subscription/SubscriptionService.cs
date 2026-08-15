using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Contracts.Subscription;

namespace DDD.Application.Subscription;

public class SubscriptionService
{
    private readonly ISubscriptionPlanRepository _planRepository;
    private readonly ISubscriptionRepository _subscriptionRepository;

    public SubscriptionService(
        ISubscriptionPlanRepository planRepository,
        ISubscriptionRepository subscriptionRepository)
    {
        _planRepository = planRepository;
        _subscriptionRepository = subscriptionRepository;
    }

    public async Task<List<SubscriptionPlanDto>> GetAllPlansAsync()
    {
        var plans = await _planRepository.GetAllAsync();
        return plans.Select(MapPlanToDto).ToList();
    }

    public async Task<List<SubscriptionPlanDto>> GetActivePlansAsync()
    {
        var plans = await _planRepository.GetActiveAsync();
        return plans.Select(MapPlanToDto).ToList();
    }

    public async Task<SubscriptionPlanDto?> GetPlanByIdAsync(Guid id)
    {
        var plan = await _planRepository.GetByIdAsync(id);
        return plan == null ? null : MapPlanToDto(plan);
    }

    public async Task<SubscriptionDto?> GetActiveSubscriptionAsync(Guid customerId)
    {
        var subscription = await _subscriptionRepository.GetActiveByCustomerIdAsync(customerId);
        return subscription == null ? null : MapSubscriptionToDto(subscription);
    }

    public async Task<SubscriptionPlanDto> CreatePlanAsync(CreateSubscriptionPlanRequest request)
    {
        var plan = new Domain.Entities.SubscriptionPlan
        {
            Name = request.Name,
            Description = request.Description,
            PlanType = request.PlanType,
            Price = request.Price,
            DiscountedPrice = request.DiscountedPrice,
            DurationDays = request.DurationDays,
            IsActive = true,
            SortOrder = request.SortOrder
        };

        await _planRepository.AddAsync(plan);
        return MapPlanToDto(plan);
    }

    public async Task<SubscriptionPlanDto> UpdatePlanAsync(Guid id, UpdateSubscriptionPlanRequest request)
    {
        var plan = await _planRepository.GetByIdAsync(id);
        if (plan == null) throw new InvalidOperationException("Subscription plan not found");

        if (request.Name != null) plan.Name = request.Name;
        if (request.Description != null) plan.Description = request.Description;
        if (request.PlanType != null) plan.PlanType = request.PlanType;
        if (request.Price.HasValue) plan.Price = request.Price.Value;
        if (request.DiscountedPrice.HasValue) plan.DiscountedPrice = request.DiscountedPrice.Value;
        if (request.DurationDays.HasValue) plan.DurationDays = request.DurationDays.Value;
        if (request.IsActive.HasValue) plan.IsActive = request.IsActive.Value;
        if (request.SortOrder.HasValue) plan.SortOrder = request.SortOrder.Value;

        plan.UpdatedAt = DateTime.UtcNow;
        await _planRepository.UpdateAsync(plan);
        return MapPlanToDto(plan);
    }

    public async Task DeletePlanAsync(Guid id)
    {
        await _planRepository.DeleteAsync(id);
    }

    public async Task<SubscriptionDto> CreateSubscriptionAsync(CreateSubscriptionRequest request)
    {
        var plan = await _planRepository.GetByIdAsync(request.SubscriptionPlanId);
        if (plan == null) throw new InvalidOperationException("Subscription plan not found");

        var subscription = new Domain.Entities.Subscription
        {
            CustomerId = request.CustomerId,
            SubscriptionPlanId = request.SubscriptionPlanId,
            StartDate = DateTime.UtcNow,
            EndDate = DateTime.UtcNow.AddDays(plan.DurationDays),
            Amount = plan.DiscountedPrice ?? plan.Price,
            PaymentMethod = request.PaymentMethod,
            PaymentId = request.PaymentId,
            Status = "Active"
        };

        await _subscriptionRepository.AddAsync(subscription);
        return MapSubscriptionToDto(subscription);
    }

    public async Task<SubscriptionDto> CancelSubscriptionAsync(Guid id)
    {
        var subscription = await _subscriptionRepository.GetByIdAsync(id);
        if (subscription == null) throw new InvalidOperationException("Subscription not found");

        subscription.Status = "Cancelled";
        await _subscriptionRepository.UpdateAsync(subscription);
        return MapSubscriptionToDto(subscription);
    }

    private static SubscriptionPlanDto MapPlanToDto(Domain.Entities.SubscriptionPlan plan)
    {
        return new SubscriptionPlanDto
        {
            Id = plan.Id,
            Name = plan.Name,
            Description = plan.Description,
            PlanType = plan.PlanType,
            Price = plan.Price,
            DiscountedPrice = plan.DiscountedPrice,
            DurationDays = plan.DurationDays,
            IsActive = plan.IsActive,
            SortOrder = plan.SortOrder
        };
    }

    private static SubscriptionDto MapSubscriptionToDto(Domain.Entities.Subscription subscription)
    {
        return new SubscriptionDto
        {
            Id = subscription.Id,
            CustomerId = subscription.CustomerId,
            SubscriptionPlanId = subscription.SubscriptionPlanId,
            PlanName = subscription.SubscriptionPlan?.Name ?? "",
            StartDate = subscription.StartDate,
            EndDate = subscription.EndDate,
            Amount = subscription.Amount,
            PaymentMethod = subscription.PaymentMethod,
            PaymentId = subscription.PaymentId,
            Status = subscription.Status
        };
    }
}