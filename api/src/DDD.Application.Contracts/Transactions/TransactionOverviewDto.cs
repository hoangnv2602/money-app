namespace DDD.Transactions;

/// <summary>
/// Số liệu cho màn hình tổng quan của app: gộp mọi ví của người dùng trong một tháng.
/// Gom vào một endpoint để app không phải gọi lần lượt từng ví rồi tự cộng.
/// </summary>
public class TransactionOverviewDto
{
    public int Month { get; set; }
    public int Year { get; set; }

    /// <summary>Loại tiền của các con số dưới đây (lấy theo ví mặc định).</summary>
    public string Currency { get; set; } = "VND";

    /// <summary>Tổng thu trong tháng, không tính hai vế chuyển tiền.</summary>
    public decimal TotalIncome { get; set; }

    /// <summary>Tổng chi trong tháng, không tính hai vế chuyển tiền.</summary>
    public decimal TotalExpense { get; set; }

    /// <summary>Thu trừ chi; âm nghĩa là tháng này tiêu quá thu.</summary>
    public decimal NetAmount { get; set; }

    /// <summary>Tổng chi tháng trước, để app so sánh mà không phải gọi thêm lần nữa.</summary>
    public decimal PreviousMonthExpense { get; set; }

    /// <summary>
    /// Chi trung bình mỗi ngày tính đến hiện tại trong tháng. Tháng đã qua thì chia cho
    /// trọn số ngày của tháng, tháng đang diễn ra thì chia cho số ngày đã trôi qua —
    /// chia cho cả tháng khi mới ngày mùng 3 sẽ ra con số vô nghĩa.
    /// </summary>
    public decimal AverageDailyExpense { get; set; }

    /// <summary>Danh mục chi nhiều nhất, giảm dần.</summary>
    public List<CategorySpendingDto> TopSpending { get; set; } = [];

    /// <summary>Giao dịch mới nhất của mọi ví.</summary>
    public List<TransactionDto> RecentTransactions { get; set; } = [];
}
