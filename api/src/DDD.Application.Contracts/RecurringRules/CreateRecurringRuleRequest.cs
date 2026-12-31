using DDD.Transactions;

namespace DDD.RecurringRules;

public class CreateRecurringRuleRequest
{
    /// <summary>
    /// Id do client sinh, dùng khi tạo bản ghi lúc không có mạng. Id đã tồn tại thì trả lại
    /// chính bản ghi đó: hàng đợi ngoại tuyến có thể gửi một thao tác hai lần.
    /// </summary>
    public Guid? Id { get; set; }

    public Guid CategoryId { get; set; }

    /// <summary>Bỏ trống thì dùng ví mặc định của người dùng.</summary>
    public Guid? WalletId { get; set; }

    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }

    /// <summary>1=Daily, 2=Weekly, 3=BiWeekly, 4=Monthly, 5=Quarterly, 6=Yearly</summary>
    public int Frequency { get; set; } = 4;

    /// <summary>Ngày trong tháng (1-31) cho chu kỳ tháng/quý/năm. Bỏ trống thì lấy theo StartDate.</summary>
    public int? DayOfMonth { get; set; }

    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }

    /// <summary>Hoá đơn: chỉ nhắc khi tới hạn, không tự ghi giao dịch. Chỉ dùng cho khoản chi.</summary>
    public bool IsBill { get; set; }
}
