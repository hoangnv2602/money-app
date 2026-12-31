namespace DDD.Budgets;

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

    /// <summary>Tính từ giao dịch chi trong kỳ, không lưu trong DB.</summary>
    public decimal SpentAmount { get; set; }

    /// <summary>Còn lại, có thể âm khi tiêu quá hạn mức.</summary>
    public decimal RemainingAmount { get; set; }

    /// <summary>Phần trăm đã dùng, làm tròn 2 chữ số. 0 khi hạn mức bằng 0.</summary>
    public decimal UsagePercent { get; set; }

    public int PeriodType { get; set; }
    public string PeriodTypeName { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }

    /// <summary>Hết kỳ này thì server tự tạo kỳ kế tiếp cùng độ dài, cùng hạn mức.</summary>
    public bool IsRecurring { get; set; }

    public Guid? CategoryId { get; set; }
    public string? CategoryName { get; set; }

    /// <summary>Các danh mục khác cùng nằm trong hạn mức, ngoài <see cref="CategoryId"/>.</summary>
    public List<Guid> ExtraCategoryIds { get; set; } = [];

    /// <summary>Tính mọi danh mục chưa có ngân sách riêng cùng kỳ.</summary>
    public bool IsRemaining { get; set; }

    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}
