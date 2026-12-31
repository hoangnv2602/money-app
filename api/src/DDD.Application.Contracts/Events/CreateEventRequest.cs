namespace DDD.Events;

public class CreateEventRequest
{
    /// <summary>Id do máy sinh; gửi lại cùng id thì trả về bản đã có.</summary>
    public Guid? Id { get; set; }

    public string Name { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }

    /// <summary>Bỏ trống = mọi ví của mình.</summary>
    public Guid? WalletId { get; set; }
}
