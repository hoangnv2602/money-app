namespace DDD.Assistant;

/// <summary>Số lượt dùng AI của một người trong một ngày. Mỗi lượt tốn tiền thật nên phải đếm được.</summary>
public class AiUsage
{
    public Guid CustomerId { get; set; }
    public DateOnly Day { get; set; }
    public AiFeature Feature { get; set; }
    public int Count { get; set; }
}
