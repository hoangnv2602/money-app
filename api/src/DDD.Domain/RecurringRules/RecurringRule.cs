using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using DDD.Categories;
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
    /// Mốc chạy kế tiếp sau <paramref name="current"/>. Với chu kỳ theo tháng thì cộng
    /// tháng rồi gắn lại vào <see cref="DayOfMonth"/>, nhờ vậy "ngày 31" không trôi thành
    /// "ngày 28" ở các tháng sau khi đã đi qua tháng 2.
    /// </summary>
    public DateTime CalculateNextRunDate(DateTime current)
    {
        if (!Frequency.IsMonthBased())
        {
            var days = Frequency switch
            {
                RecurrenceFrequency.Daily => 1,
                RecurrenceFrequency.Weekly => 7,
                RecurrenceFrequency.BiWeekly => 14,
                _ => 1
            };

            return current.AddDays(days);
        }

        var months = Frequency switch
        {
            RecurrenceFrequency.Monthly => 1,
            RecurrenceFrequency.Quarterly => 3,
            RecurrenceFrequency.Yearly => 12,
            _ => 1
        };

        var anchorDay = DayOfMonth ?? current.Day;
        var next = current.AddMonths(months);
        var day = Math.Min(anchorDay, DateTime.DaysInMonth(next.Year, next.Month));

        return new DateTime(next.Year, next.Month, day, current.Hour, current.Minute, current.Second, current.Kind);
    }
}
