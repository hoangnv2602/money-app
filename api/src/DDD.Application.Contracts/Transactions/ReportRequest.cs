namespace DDD.Transactions;

/// <summary>Khoảng ngày theo giờ Việt Nam, gồm cả hai đầu.</summary>
public class ReportRequest
{
    public DateOnly From { get; set; }
    public DateOnly To { get; set; }

    /// <summary>Bỏ trống thì gộp mọi ví của mình cùng loại tiền với ví mặc định.</summary>
    public Guid? WalletId { get; set; }

    /// <summary>Chỉ xem một danh mục, gồm cả danh mục con.</summary>
    public Guid? CategoryId { get; set; }
}
