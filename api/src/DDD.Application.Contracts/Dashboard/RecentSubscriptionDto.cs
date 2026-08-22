namespace DDD.Dashboard;

public class RecentSubscriptionDto
{
    public Guid Id { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public string PlanName { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
}
