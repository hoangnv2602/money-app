namespace DDD.Events;

public class EventDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public Guid? WalletId { get; set; }
    public DateTime CreatedAt { get; set; }
}
