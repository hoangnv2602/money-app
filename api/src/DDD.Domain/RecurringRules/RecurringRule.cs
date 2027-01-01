using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using DDD.Categories;
using DDD.Common;
using DDD.Customers;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.RecurringRules;

/// <summary>
/// Quy tắc sinh giao dịch định kỳ (tiền nhà, lương, phí thuê bao...).
/// Job nền đọc <see cref="NextRunDate"/> để biết khi nào phải sinh giao dịch tiếp theo.
/// </summary>
public class RecurringRule
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    public Guid CategoryId { get; set; }
    public Category? Category { get; set; }

    public Guid WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    [Required]
    [MaxLength(255)]
    public string Description { get; set; } = string.Empty;

    [Column(TypeName = "decimal(18,2)")]
    public decimal Amount { get; set; }

    public TransactionType TransactionType { get; set; }

    /// <summary>
    /// Hoá đơn: số tiền mỗi kỳ có thể khác và người dùng tự trả, nên job nền chỉ nhắc chứ không
    /// ghi giao dịch. <see cref="NextRunDate"/> là hạn trả của kỳ đang chờ.
    /// </summary>
    public bool IsBill { get; set; }

    public RecurrenceFrequency Frequency { get; set; } = RecurrenceFrequency.Monthly;

    /// <summary>
    /// Mốc ngày trong tháng cho chu kỳ tháng/quý/năm, 1-31. Tháng nào ngắn hơn thì lùi về
    /// ngày cuối tháng (chọn 31 thì tháng 2 rơi vào 28/29). Bỏ qua với chu kỳ ngày/tuần.
    /// </summary>
    public int? DayOfMonth { get; set; }

    /// <summary>Lần sinh giao dịch tiếp theo.</summary>
    public DateTime NextRunDate { get; set; }

    /// <summary>
    /// Lần cuối job sinh giao dịch thành công. Dùng để đối soát khi job chạy trùng
    /// hoặc dừng giữa chừng.
    /// </summary>
    public DateTime? LastRunDate { get; set; }

    public DateTime? EndDate { get; set; }

    /// <summary>
    /// Mốc NextRunDate đã gửi push "sắp đến hạn" gần nhất. Chống gửi trùng nhiều lần cho
    /// cùng một occurrence khi job nền chạy lại trước khi occurrence đó được xử lý xong.
    /// </summary>
    public DateTime? LastNotifiedAt { get; set; }

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation
    public ICollection<Transaction> GeneratedTransactions { get; set; } = new List<Transaction>();

    /// <summary>
    /// Chuyển hoá đơn sang kỳ sau. Kỳ đó đã được trả rồi (máy khác vừa trả, hoặc client gửi lại) thì
    /// không làm gì. So theo ngày: trình duyệt cắt phần lẻ dưới mili giây của mốc thời gian.
    /// </summary>
    public bool CompleteOccurrence(DateTime dueDate, DayZone zone)
    {
        if (!IsBill || !IsActive || zone.Today(dueDate) != zone.Today(NextRunDate)) return false;

        LastRunDate = NextRunDate;
        NextRunDate = CalculateNextRunDate(NextRunDate, zone);
        if (NextRunDate > EndDate) IsActive = false;
        UpdatedAt = DateTime.UtcNow;
        return true;
    }

    /// <summary>
    /// Đổi ngày trả của hoá đơn thì kỳ đang chờ cũng dời theo, trong cùng tháng. Giao dịch tự ghi thì
    /// không: dời về ngày đã qua là job ghi ngay một khoản mà người dùng không ngờ tới.
    /// </summary>
    public void AlignBillToDayOfMonth(DayZone zone)
    {
        if (!IsBill || !Frequency.IsMonthBased() || DayOfMonth is not { } anchor) return;

        var local = zone.Local(NextRunDate);
        var day = Math.Min(anchor, DateTime.DaysInMonth(local.Year, local.Month));
        NextRunDate = zone.ToUtc(local.AddDays(day - local.Day));
    }

    /// <summary>
    /// Mốc chạy kế tiếp sau <paramref name="current"/>. Với chu kỳ theo tháng thì cộng
    /// tháng rồi gắn lại vào <see cref="DayOfMonth"/>, nhờ vậy "ngày 31" không trôi thành
    /// "ngày 28" ở các tháng sau khi đã đi qua tháng 2.
    /// </summary>
    public DateTime CalculateNextRunDate(DateTime current, DayZone zone)
    {
        // Cộng trên lịch của người dùng: 0 giờ ngày 5 ở Việt Nam là ngày 4 theo UTC, và cộng thẳng 7 ngày qua
        // lúc đổi giờ mùa hè thì khoản 0 giờ thứ Hai lùi về 23 giờ Chủ Nhật.
        var local = zone.Local(current);

        if (!Frequency.IsMonthBased())
        {
            var days = Frequency switch
            {
                RecurrenceFrequency.Daily => 1,
                RecurrenceFrequency.Weekly => 7,
                RecurrenceFrequency.BiWeekly => 14,
                _ => 1
            };

            return zone.ToUtc(local.AddDays(days));
        }

        var months = Frequency switch
        {
            RecurrenceFrequency.Monthly => 1,
            RecurrenceFrequency.Quarterly => 3,
            RecurrenceFrequency.Yearly => 12,
            _ => 1
        };

        var next = local.AddMonths(months);
        var day = Math.Min(DayOfMonth ?? local.Day, DateTime.DaysInMonth(next.Year, next.Month));

        return zone.ToUtc(next.AddDays(day - next.Day));
    }
}
