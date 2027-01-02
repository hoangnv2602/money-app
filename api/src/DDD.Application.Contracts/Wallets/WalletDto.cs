namespace DDD.Wallets;

public class WalletDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public string Name { get; set; } = string.Empty;

    /// <summary>Số dư ban đầu khi tạo ví.</summary>
    public decimal InitialBalance { get; set; }

    /// <summary>Số dư hiện tại = số dư ban đầu + tổng phát sinh của các giao dịch.</summary>
    public decimal Balance { get; set; }

    public string Currency { get; set; } = "VND";
    public string Color { get; set; } = string.Empty;

    /// <summary>Null = chưa chọn, client tự hiện theo tên và loại ví.</summary>
    public string? Icon { get; set; }

    /// <summary>1=Cash, 2=Bank, 3=EWallet, 4=Savings, 5=Credit</summary>
    public int WalletType { get; set; }

    public string? BankName { get; set; }
    public string? Note { get; set; }
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public bool ExcludeFromTotal { get; set; }

    /// <summary>Thời điểm tạo ví — client dùng để sắp xếp và hiển thị.</summary>
    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// Số tiền mục tiêu nếu ví đang được dùng làm mục tiêu tiết kiệm; null = ví thường.
    /// Không có entity Goal riêng — xem <see cref="DDD.Wallets.Wallet.TargetAmount"/>.
    /// </summary>
    public decimal? TargetAmount { get; set; }

    /// <summary>Hạn hoàn thành; null = không đặt hạn.</summary>
    public DateTime? TargetDate { get; set; }

    /// <summary>Còn thiếu bao nhiêu để đạt mục tiêu; null khi ví không có mục tiêu.</summary>
    public decimal? RemainingAmount { get; set; }

    /// <summary>Phần trăm hoàn thành, chặn trên ở 100; null khi ví không có mục tiêu.</summary>
    public decimal? ProgressPercent { get; set; }

    /// <summary>Số ngày còn lại tới hạn; âm là đã quá hạn. Null khi không đặt hạn hoặc ví không có mục tiêu.</summary>
    public int? DaysLeft { get; set; }

    /// <summary>Cần để dành mỗi tháng để kịp hạn. Null khi không đặt hạn, đã đạt, hoặc hạn đã qua.</summary>
    public decimal? MonthlyContributionNeeded { get; set; }

    /// <summary>1=Đang thực hiện, 2=Hoàn thành, 3=Quá hạn. Null khi ví không có mục tiêu.</summary>
    public int? GoalStatus { get; set; }
    public string? GoalStatusName { get; set; }

    public decimal? CreditLimit { get; set; }
    public int? StatementDay { get; set; }
    public int? PaymentDueDay { get; set; }

    /// <summary>Còn tiêu được bằng thẻ = hạn mức + số dư (số dư âm là đang nợ).</summary>
    public decimal? AvailableCredit { get; set; }

    /// <summary>Hạn trả gần nhất tính từ hôm nay; null khi không đặt ngày trả.</summary>
    public DateOnly? NextDueDate { get; set; }

    public int? SortOrder { get; set; }

    /// <summary>Danh mục không dùng ở ví này.</summary>
    public List<Guid> HiddenCategoryIds { get; set; } = [];

    /// <summary>
    /// Quyền của người đang xem trên ví của người khác: 1=Chỉ xem, 2=Được ghi giao dịch.
    /// Null nghĩa là ví của chính mình.
    /// </summary>
    public int? SharePermission { get; set; }

    /// <summary>Tên chủ ví; null khi là ví của chính mình.</summary>
    public string? OwnerName { get; set; }

    /// <summary>
    /// Ví có khoản do người khác ghi, nên dòng giao dịch phải nói rõ ai ghi. Chỉ có ở danh sách ví.
    /// </summary>
    public bool HasOtherRecorders { get; set; }
}
