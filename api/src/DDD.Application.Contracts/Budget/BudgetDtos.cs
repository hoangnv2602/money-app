namespace DDD.Application.Contracts.Budget;

public class BudgetDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }

    /// <summary>Null = ngân sách áp dụng cho mọi ví.</summary>
    public Guid? WalletId { get; set; }
    public string? WalletName { get; set; }

    public string Name { get; set; } = string.Empty;

    /// <summary>Loại tiền của hạn mức; chỉ giao dịch ở ví cùng loại tiền mới được tính vào.</summary>
    public string Currency { get; set; } = "VND";

    public decimal Amount { get; set; }

    /// <summary>Tính từ giao dịch chi trong tháng, không lưu trong DB.</summary>
    public decimal SpentAmount { get; set; }

    /// <summary>Còn lại, có thể âm khi tiêu quá hạn mức.</summary>
    public decimal RemainingAmount { get; set; }

    /// <summary>Phần trăm đã dùng, làm tròn 2 chữ số. 0 khi hạn mức bằng 0.</summary>
    public decimal UsagePercent { get; set; }

    public int Month { get; set; }
    public int Year { get; set; }
    public Guid? CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}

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
    public int Month { get; set; }
    public int Year { get; set; }

    /// <summary>Bỏ trống = ngân sách tổng, không bó theo danh mục.</summary>
    public Guid? CategoryId { get; set; }
}

public class UpdateBudgetRequest
{
    public string? Name { get; set; }
    public decimal? Amount { get; set; }
    public bool? IsActive { get; set; }
}
