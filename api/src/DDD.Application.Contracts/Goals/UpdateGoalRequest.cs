namespace DDD.Goals;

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
