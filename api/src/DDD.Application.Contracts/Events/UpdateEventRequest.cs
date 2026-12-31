namespace DDD.Events;

/// <summary>Trường null là không đổi.</summary>
public class UpdateEventRequest
{
    public string? Name { get; set; }
    public DateTime? StartDate { get; set; }

    /// <summary><see cref="DateTime.MinValue"/> = bỏ ngày kết thúc.</summary>
    public DateTime? EndDate { get; set; }

    /// <summary><see cref="Guid.Empty"/> = mọi ví.</summary>
    public Guid? WalletId { get; set; }
}
