namespace DDD.Goals;

public class CreateGoalRequest
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }

    /// <summary>Bỏ trống = mục tiêu chưa gắn ví, số tích luỹ sẽ là 0.</summary>
    public Guid? WalletId { get; set; }

    public decimal TargetAmount { get; set; }
    public DateTime? TargetDate { get; set; }
}
