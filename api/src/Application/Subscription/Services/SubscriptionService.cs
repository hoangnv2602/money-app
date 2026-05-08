using Api.Src.Application.Subscription.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Shared.Application.Common;
using SubscriptionEntity = Api.Src.Domain.Entities.Subscription;
using CustomerEntity = Api.Src.Domain.Entities.Customer;

namespace Api.Src.Application.Subscription.Services;

public interface ISubscriptionService
{
    Task<Result<SubscriptionDto>> CreateAsync(CreateSubscriptionRequest request, CancellationToken ct = default);
    Task<Result<SubscriptionDto>> UpdateAsync(int id, UpdateSubscriptionRequest request, CancellationToken ct = default);
    Task<Result<SubscriptionPagedResult>> GetAllAsync(int page, int pageSize, string? status, CancellationToken ct = default);
    Task<Result<SubscriptionDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result<SubscriptionDto>> GetActiveByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<Result<IEnumerable<SubscriptionDto>>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
    Task<Result> ActivateAsync(int id, CancellationToken ct = default);
    Task<Result> CancelAsync(int id, CancellationToken ct = default);
}

public class SubscriptionService : ISubscriptionService
{
    private readonly ISubscriptionRepository _subscriptionRepository;
    private readonly ICustomerRepository _customerRepository;

    public SubscriptionService(ISubscriptionRepository subscriptionRepository, ICustomerRepository customerRepository)
    {
        _subscriptionRepository = subscriptionRepository;
        _customerRepository = customerRepository;
    }

    public async Task<Result<SubscriptionDto>> CreateAsync(CreateSubscriptionRequest request, CancellationToken ct = default)
    {
        // Validate customer exists
        var customer = await _customerRepository.GetByIdAsync(request.CustomerId, ct);
        if (customer == null)
        {
            return Result<SubscriptionDto>.Failure("Customer không tìm thấy", "CUSTOMER_NOT_FOUND");
        }

        // Calculate end date based on plan type
        var startDate = DateTime.UtcNow;
        var endDate = request.PlanType.ToUpper() == "YEARLY" 
            ? startDate.AddYears(1) 
            : startDate.AddMonths(1);

        var subscription = new SubscriptionEntity
        {
            CustomerId = request.CustomerId,
            PlanType = request.PlanType.ToUpper(),
            Status = "PENDING", // Will be activated after payment confirmed
            StartDate = startDate,
            EndDate = endDate,
            Amount = request.Amount,
            PaymentMethod = request.PaymentMethod,
            PaymentProvider = request.PaymentProvider,
            PaymentTransactionId = request.PaymentTransactionId,
            AutoRenew = request.AutoRenew,
            CreationTime = DateTime.UtcNow
        };

        await _subscriptionRepository.AddAsync(subscription, ct);

        return Result<SubscriptionDto>.Success(MapToDto(subscription, customer));
    }

    public async Task<Result<SubscriptionDto>> UpdateAsync(int id, UpdateSubscriptionRequest request, CancellationToken ct = default)
    {
        var subscription = await _subscriptionRepository.GetByIdAsync(id, ct);
        if (subscription == null)
        {
            return Result<SubscriptionDto>.Failure("Subscription không tìm thấy", "NOT_FOUND");
        }

        if (!string.IsNullOrEmpty(request.PlanType))
            subscription.PlanType = request.PlanType.ToUpper();
        if (!string.IsNullOrEmpty(request.Status))
            subscription.Status = request.Status;
        if (request.EndDate.HasValue)
            subscription.EndDate = request.EndDate.Value;
        if (request.PaymentMethod != null)
            subscription.PaymentMethod = request.PaymentMethod;
        if (request.PaymentProvider != null)
            subscription.PaymentProvider = request.PaymentProvider;
        if (request.PaymentTransactionId != null)
            subscription.PaymentTransactionId = request.PaymentTransactionId;
        if (request.AutoRenew.HasValue)
            subscription.AutoRenew = request.AutoRenew.Value;

        await _subscriptionRepository.UpdateAsync(subscription, ct);

        return Result<SubscriptionDto>.Success(MapToDto(subscription, subscription.Customer!));
    }

    public async Task<Result<SubscriptionPagedResult>> GetAllAsync(
        int page, int pageSize, string? status, CancellationToken ct = default)
    {
        var (subscriptions, total) = await _subscriptionRepository.GetAllAsync(page, pageSize, status, ct);

        return Result<SubscriptionPagedResult>.Success(new SubscriptionPagedResult
        {
            Subscriptions = subscriptions.Select(s => MapToDto(s, s.Customer!)),
            Total = total,
            Page = page,
            PageSize = pageSize
        });
    }

    public async Task<Result<SubscriptionDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var subscription = await _subscriptionRepository.GetByIdAsync(id, ct);
        if (subscription == null)
        {
            return Result<SubscriptionDto>.Failure("Subscription không tìm thấy", "NOT_FOUND");
        }

        return Result<SubscriptionDto>.Success(MapToDto(subscription, subscription.Customer!));
    }

    public async Task<Result<SubscriptionDto>> GetActiveByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        var subscription = await _subscriptionRepository.GetActiveByCustomerIdAsync(customerId, ct);
        if (subscription == null)
        {
            return Result<SubscriptionDto>.Failure("Không có active subscription", "NO_ACTIVE_SUBSCRIPTION");
        }

        return Result<SubscriptionDto>.Success(MapToDto(subscription, subscription.Customer!));
    }

    public async Task<Result<IEnumerable<SubscriptionDto>>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        var subscriptions = await _subscriptionRepository.GetByCustomerIdAsync(customerId, ct);
        return Result<IEnumerable<SubscriptionDto>>.Success(subscriptions.Select(s => MapToDto(s, s.Customer!)));
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var subscription = await _subscriptionRepository.GetByIdAsync(id, ct);
        if (subscription == null)
        {
            return Result.Failure("Subscription không tìm thấy", "NOT_FOUND");
        }

        await _subscriptionRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result> ActivateAsync(int id, CancellationToken ct = default)
    {
        var subscription = await _subscriptionRepository.GetByIdAsync(id, ct);
        if (subscription == null)
        {
            return Result.Failure("Subscription không tìm thấy", "NOT_FOUND");
        }

        subscription.Status = "ACTIVE";
        await _subscriptionRepository.UpdateAsync(subscription, ct);

        return Result.Success();
    }

    public async Task<Result> CancelAsync(int id, CancellationToken ct = default)
    {
        var subscription = await _subscriptionRepository.GetByIdAsync(id, ct);
        if (subscription == null)
        {
            return Result.Failure("Subscription không tìm thấy", "NOT_FOUND");
        }

        subscription.Status = "CANCELLED";
        await _subscriptionRepository.UpdateAsync(subscription, ct);

        return Result.Success();
    }

    private static SubscriptionDto MapToDto(SubscriptionEntity subscription, CustomerEntity customer)
    {
        return new SubscriptionDto
        {
            Id = subscription.Id,
            CustomerId = subscription.CustomerId,
            CustomerName = customer.FullName,
            CustomerEmail = customer.Email,
            PlanType = subscription.PlanType,
            Status = subscription.Status,
            StartDate = subscription.StartDate,
            EndDate = subscription.EndDate,
            Amount = subscription.Amount,
            PaymentMethod = subscription.PaymentMethod,
            PaymentProvider = subscription.PaymentProvider,
            PaymentTransactionId = subscription.PaymentTransactionId,
            AutoRenew = subscription.AutoRenew,
            CreationTime = subscription.CreationTime
        };
    }
}