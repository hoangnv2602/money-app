using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using DDD.Categories;
using DDD.Common;
using DDD.Customers;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.Budgets;

/// <summary>
/// Hạn mức chi tiêu của một người dùng trong một khoảng ngày (<see cref="StartDate"/> -
/// <see cref="EndDate"/>), thuộc một trong các loại kỳ ở <see cref="BudgetPeriodType"/>.
/// Ngân sách thuộc về người dùng chứ không thuộc ví: "Ăn uống 5 triệu/tháng" phải tính
/// mọi khoản ăn uống bất kể trả bằng ví nào. <see cref="WalletId"/> chỉ dùng khi người
/// dùng cố ý bó ngân sách vào một ví.
/// Số đã tiêu không lưu ở đây mà tính từ <see cref="Transaction"/> khi cần.
/// </summary>
public class Budget : ISyncable
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    /// <summary>Null = áp dụng cho mọi ví của người dùng.</summary>
    public Guid? WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Loại tiền của hạn mức. Bắt buộc phải có: số đã tiêu được cộng từ giao dịch của
    /// nhiều ví, mà mỗi ví một loại tiền — không có cột này thì 40 USD sẽ bị cộng thẳng
    /// vào hạn mức tính bằng VND.
    /// </summary>
    [Required]
    [MaxLength(3)]
    public string Currency { get; set; } = "VND";

    [Column(TypeName = "decimal(18,2)")]
    public decimal Amount { get; set; }

    public BudgetPeriodType PeriodType { get; set; } = BudgetPeriodType.Month;

    /// <summary>Ngày đầu kỳ, 00:00 UTC.</summary>
    public DateTime StartDate { get; set; }

    /// <summary>Ngày cuối kỳ (bao gồm), 00:00 UTC — kỳ chứa ngày X khi StartDate &lt;= X &lt;= EndDate.</summary>
    public DateTime EndDate { get; set; }

    /// <summary>Hết kỳ này thì job nền tự tạo kỳ kế tiếp cùng độ dài, cùng hạn mức.</summary>
    public bool IsRecurring { get; set; }

    /// <summary>
    /// Đã sinh kỳ kế tiếp chưa. Chặn job nền sinh trùng khi chạy lại (server tắt/deploy
    /// giữa chừng) — xem <see cref="BudgetService.ProcessRecurringBudgetsInternalAsync"/>.
    /// </summary>
    public bool HasRecurredForward { get; set; }

    /// <summary>Null = ngân sách tổng cho cả kỳ, không bó theo danh mục.</summary>
    public Guid? CategoryId { get; set; }
    public Category? Category { get; set; }

    /// <summary>Các danh mục khác cùng nằm trong hạn mức này, ngoài <see cref="CategoryId"/>.</summary>
    public List<Guid> ExtraCategoryIds { get; set; } = [];

    /// <summary>
    /// Ngân sách "các danh mục còn lại": mọi khoản chi thuộc danh mục chưa có ngân sách nào
    /// cùng ví, cùng loại tiền và cùng kỳ. Danh sách đó tính lúc đọc chứ không lưu, vì thêm hay
    /// xoá một ngân sách khác là nó đổi.
    /// </summary>
    public bool IsRemaining { get; set; }

    [NotMapped]
    public IEnumerable<Guid> CategoryIds =>
        CategoryId is { } first ? ExtraCategoryIds.Prepend(first) : ExtraCategoryIds;

    /// <summary>
    /// Hai ngân sách cùng ví, cùng loại tiền có cùng tính một danh mục không. Danh mục cha và
    /// con không coi là trùng: đặt riêng cho "Ăn sáng" trong "Ăn uống" là hợp lệ.
    /// </summary>
    public bool SharesScopeWith(Budget other) =>
        WalletId == other.WalletId && Currency == other.Currency && IsRemaining == other.IsRemaining
        && (CategoryId == null ? other.CategoryId == null : CategoryIds.Intersect(other.CategoryIds).Any());

    public bool IsActive { get; set; } = true;

    public const int NearLimitPercent = 75;

    /// <summary>
    /// Mức cao nhất đã báo cho người dùng trong kỳ này, để mỗi mức chỉ báo một lần. Đây là
    /// dấu "đã báo", không phải tình trạng hiện tại: muốn biết đã tiêu bao nhiêu thì luôn
    /// tính từ giao dịch.
    /// </summary>
    public BudgetAlertLevel AlertedLevel { get; set; }

    public BudgetAlertLevel AlertLevelFor(decimal spent) =>
        spent > Amount ? BudgetAlertLevel.Exceeded
        : spent * 100 >= Amount * NearLimitPercent ? BudgetAlertLevel.NearLimit
        : BudgetAlertLevel.None;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    /// <summary>Có giá trị nghĩa là bản ghi đã bị xoá; xem <see cref="ISoftDelete"/>.</summary>
    public DateTime? DeletedAt { get; set; }

    /// <summary>
    /// Mốc bắt đầu/kết thúc của kỳ kế tiếp, cùng loại và cùng độ dài với kỳ này. Tuần/tuỳ
    /// chỉnh thì cộng thẳng số ngày; tháng/quý/năm thì cộng theo tháng dương lịch để không
    /// trôi ngày qua các tháng ngắn/dài khác nhau (yêu cầu <see cref="StartDate"/> đã là
    /// ngày 1 của tháng/quý/năm — <see cref="BudgetService"/> đảm bảo điều này lúc tạo).
    /// </summary>
    public (DateTime NextStart, DateTime NextEnd) CalculateNextPeriod()
    {
        switch (PeriodType)
        {
            case BudgetPeriodType.Week:
                return (StartDate.AddDays(7), EndDate.AddDays(7));

            case BudgetPeriodType.Custom:
                var span = EndDate - StartDate;
                var nextStart = EndDate.AddDays(1);
                return (nextStart, nextStart.Add(span));

            case BudgetPeriodType.Month:
            case BudgetPeriodType.Quarter:
            case BudgetPeriodType.Year:
            default:
                var months = PeriodType switch
                {
                    BudgetPeriodType.Quarter => 3,
                    BudgetPeriodType.Year => 12,
                    _ => 1
                };
                var start = StartDate.AddMonths(months);
                var end = start.AddMonths(months).AddDays(-1);
                return (start, end);
        }
    }
}
