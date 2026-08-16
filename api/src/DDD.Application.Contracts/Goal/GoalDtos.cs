namespace DDD.Application.Contracts.Goal;

/// <summary>
/// Mục tiêu tiết kiệm. Số đã tích luỹ không lưu riêng mà lấy từ số dư của ví gắn kèm —
/// nếu lưu thành một cột thì nó sẽ lệch với ví ngay lần gửi tiền đầu tiên.
/// </summary>
public class GoalDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }

    /// <summary>Ví dùng để tích luỹ; null = theo dõi thủ công, chưa gắn ví.</summary>
    public Guid? WalletId { get; set; }
    public string? WalletName { get; set; }

    public string Currency { get; set; } = "VND";

    public decimal TargetAmount { get; set; }

    /// <summary>Số dư hiện tại của ví gắn kèm; 0 khi mục tiêu chưa gắn ví nào.</summary>
    public decimal CurrentAmount { get; set; }

    /// <summary>Còn thiếu bao nhiêu; 0 khi đã đạt.</summary>
    public decimal RemainingAmount { get; set; }

    /// <summary>Phần trăm hoàn thành, làm tròn 2 chữ số, chặn trên ở 100.</summary>
    public decimal ProgressPercent { get; set; }

    public DateTime? TargetDate { get; set; }

    /// <summary>Số ngày còn lại tới hạn; âm nghĩa là đã quá hạn. Null khi không đặt hạn.</summary>
    public int? DaysLeft { get; set; }

    /// <summary>
    /// Số tiền cần để dành mỗi tháng để kịp hạn. Null khi không đặt hạn, đã đạt,
    /// hoặc hạn đã qua.
    /// </summary>
    public decimal? MonthlyContributionNeeded { get; set; }

    /// <summary>1=Đang thực hiện, 2=Hoàn thành, 3=Quá hạn, 4=Đã huỷ</summary>
    public int Status { get; set; }
    public string StatusName { get; set; } = string.Empty;

    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreateGoalRequest
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }

    /// <summary>Bỏ trống = mục tiêu chưa gắn ví, số tích luỹ sẽ là 0.</summary>
    public Guid? WalletId { get; set; }

    public decimal TargetAmount { get; set; }
    public DateTime? TargetDate { get; set; }
}

public class UpdateGoalRequest
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public Guid? WalletId { get; set; }
    public decimal? TargetAmount { get; set; }
    public DateTime? TargetDate { get; set; }

    /// <summary>1=Đang thực hiện, 2=Hoàn thành, 3=Quá hạn, 4=Đã huỷ</summary>
    public int? Status { get; set; }

    public bool? IsActive { get; set; }
}
