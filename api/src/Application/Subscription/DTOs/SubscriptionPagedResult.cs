namespace Api.Src.Application.Subscription.DTOs;

public class SubscriptionPagedResult
{
    public IEnumerable<SubscriptionDto> Subscriptions { get; set; } = Enumerable.Empty<SubscriptionDto>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}
