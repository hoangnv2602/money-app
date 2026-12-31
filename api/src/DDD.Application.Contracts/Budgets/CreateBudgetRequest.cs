namespace DDD.Budgets;

public class CreateBudgetRequest
{
    /// <summary>
    /// Id do client sinh, dùng khi tạo bản ghi lúc không có mạng.
    ///
    /// Bỏ trống thì server tự sinh như trước. Gửi lên mà id đã tồn tại thì server trả
    /// lại chính bản ghi đó thay vì báo lỗi — hàng đợi ngoại tuyến có thể gửi lại cùng
    /// một thao tác (mạng chập chờn, app bị kill giữa chừng), gửi hai lần phải ra một
    /// bản ghi chứ không phải hai.
    /// </summary>
    public Guid? Id { get; set; }

    /// <summary>Bỏ trống = ngân sách áp dụng cho mọi ví.</summary>
    public Guid? WalletId { get; set; }

    public string Name { get; set; } = string.Empty;

    /// <summary>Bỏ trống = lấy theo ví được bó, hoặc ví mặc định của người dùng.</summary>
    public string? Currency { get; set; }

    public decimal Amount { get; set; }

    /// <summary>Bỏ trống = ngân sách tổng, không bó theo danh mục.</summary>
    public Guid? CategoryId { get; set; }

    /// <summary>Thêm danh mục vào cùng hạn mức, ngoài <see cref="CategoryId"/>.</summary>
    public List<Guid>? ExtraCategoryIds { get; set; }

    /// <summary>Ngân sách cho mọi danh mục chưa có ngân sách riêng cùng kỳ. Không đi kèm danh mục.</summary>
    public bool IsRemaining { get; set; }

    /// <summary><see cref="BudgetPeriodType"/> dạng int.</summary>
    public int PeriodType { get; set; } = (int)BudgetPeriodType.Month;

    /// <summary>
    /// Mốc ngày để server tự căn về đầu/cuối kỳ chứa ngày này — bắt buộc với mọi loại
    /// kỳ trừ <see cref="BudgetPeriodType.Custom"/>. Bỏ trống thì lấy hôm nay.
    /// Server tự tính StartDate/EndDate, không nhận hai mốc đó thô từ client cho các
    /// loại kỳ theo lịch, tránh lệch múi giờ hoặc độ dài tháng do client tự tính sai.
    /// </summary>
    public DateTime? ReferenceDate { get; set; }

    /// <summary>Ngày bắt đầu tháng (1-28), chỉ dùng cho kỳ tháng: nhận lương ngày 25 thì tháng là 25 tới 24.</summary>
    public int MonthStartDay { get; set; } = 1;

    /// <summary>Chỉ dùng khi PeriodType = Custom — người dùng tự chọn khoảng ngày.</summary>
    public DateTime? StartDate { get; set; }
    public DateTime? EndDate { get; set; }

    /// <summary>Hết kỳ này thì server tự tạo kỳ kế tiếp cùng độ dài, cùng hạn mức.</summary>
    public bool IsRecurring { get; set; }
}
