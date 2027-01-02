namespace DDD.Wallets;

public class UpdateWalletRequest
{
    public string? Name { get; set; }
    public string? Color { get; set; }
    public string? Icon { get; set; }
    public string? BankName { get; set; }

    /// <summary>
    /// Null nghĩa là không đổi. Muốn xoá ghi chú thì gửi chuỗi rỗng, không gửi null.
    /// </summary>
    public string? Note { get; set; }

    public decimal? InitialBalance { get; set; }
    public bool? IsDefault { get; set; }
    public bool? IsActive { get; set; }
    public bool? ExcludeFromTotal { get; set; }

    /// <summary>
    /// Null nghĩa là không đổi. Muốn bỏ mục tiêu (ví quay lại là ví thường) thì gửi 0 —
    /// một mục tiêu thật luôn phải lớn hơn 0 nên 0 không phải giá trị hợp lệ nào khác,
    /// dùng được làm giá trị "xoá" giống cách <c>Guid.Empty</c> xoá một trường Guid?.
    /// </summary>
    public decimal? TargetAmount { get; set; }

    /// <summary>
    /// Null nghĩa là không đổi. Muốn bỏ hạn (không đặt hạn nữa) thì gửi
    /// <see cref="DateTime.MinValue"/> — không phải mốc thời gian thật nào, dùng được
    /// làm giá trị "xoá" cho trường DateTime? này.
    /// </summary>
    public DateTime? TargetDate { get; set; }

    public decimal? CreditLimit { get; set; }

    /// <summary>Null = không đổi, 0 = bỏ.</summary>
    public int? StatementDay { get; set; }

    /// <summary>Null = không đổi, 0 = bỏ.</summary>
    public int? PaymentDueDay { get; set; }

    public int? SortOrder { get; set; }

    /// <summary>Thay cả danh sách; null = không đổi, rỗng = dùng mọi danh mục.</summary>
    public List<Guid>? HiddenCategoryIds { get; set; }
}
