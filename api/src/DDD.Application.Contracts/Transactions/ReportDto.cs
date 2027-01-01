namespace DDD.Transactions;

/// <summary>
/// Báo cáo một kỳ bất kỳ. Chỉ gồm khoản đã xảy ra: khoản ghi trước cho ngày sau chưa phải tiền đã thu hay đã chi.
/// Khoản vay, nợ có tính, khoản "không tính vào báo cáo" thì không.
/// </summary>
public class ReportDto
{
    public string Currency { get; set; } = string.Empty;

    /// <summary>Còn ví dùng loại tiền khác, không nằm trong các con số này.</summary>
    public bool HasOtherCurrency { get; set; }

    /// <summary>Số dư trước và sau kỳ; kỳ đang diễn ra thì tới hết hôm nay. Null khi chỉ xem một danh mục.</summary>
    public decimal? OpeningBalance { get; set; }
    public decimal? ClosingBalance { get; set; }

    /// <summary>
    /// Phần số dư đổi mà thu trừ chi không giải thích được: chuyển ví, điều chỉnh, khoản không tính vào báo cáo và
    /// ví không tính vào tổng.
    /// </summary>
    public decimal? OtherChange { get; set; }

    public decimal TotalIncome { get; set; }
    public decimal TotalExpense { get; set; }
    public decimal NetAmount { get; set; }

    /// <summary>Chia cho số ngày đã trôi qua của kỳ.</summary>
    public decimal AverageDailyIncome { get; set; }
    public decimal AverageDailyExpense { get; set; }

    public List<ReportCategoryDto> Income { get; set; } = [];
    public List<ReportCategoryDto> Expense { get; set; } = [];

    /// <summary>Chia theo người ghi; rỗng khi chỉ có một người.</summary>
    public List<ReportMemberDto> Members { get; set; } = [];
}
