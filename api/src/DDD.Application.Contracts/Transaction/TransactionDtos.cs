namespace DDD.Application.Contracts.Transaction;

public class TransactionDto
{
    public Guid Id { get; set; }
    public Guid WalletId { get; set; }
    public string? WalletName { get; set; }
    public Guid? CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public string? CategoryIcon { get; set; }
    public string? CategoryColor { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }

    /// <summary>1=Income, 2=Expense, 3=Debt, 4=TransferOut, 5=TransferIn</summary>
    public int TransactionType { get; set; }
    public string TransactionTypeName { get; set; } = string.Empty;

    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }

    /// <summary>Có giá trị ở cả hai vế của một lần chuyển tiền.</summary>
    public Guid? TransferGroupId { get; set; }
    public Guid? CounterWalletId { get; set; }
    public string? CounterWalletName { get; set; }

    public bool IsTransfer { get; set; }
    public bool IsRecurring { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreateTransactionRequest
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

    public Guid WalletId { get; set; }
    public Guid CategoryId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }

    /// <summary>Chỉ nhận 1=Income, 2=Expense, 3=Debt. Chuyển tiền dùng endpoint riêng.</summary>
    public int TransactionType { get; set; }

    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }
}

public class UpdateTransactionRequest
{
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public string? Description { get; set; }
    public decimal? Amount { get; set; }
    public int? TransactionType { get; set; }
    public DateTime? TransactionDate { get; set; }
    public string? Note { get; set; }
}

/// <summary>Chuyển tiền giữa hai ví của cùng một người dùng.</summary>
public class CreateTransferRequest
{
    public Guid FromWalletId { get; set; }
    public Guid ToWalletId { get; set; }

    /// <summary>Số tiền trừ khỏi ví nguồn.</summary>
    public decimal Amount { get; set; }

    /// <summary>
    /// Số tiền cộng vào ví đích. Bỏ trống thì bằng <see cref="Amount"/>; điền khi hai ví
    /// khác loại tiền hoặc khi có phí chuyển khoản.
    /// </summary>
    public decimal? ReceivedAmount { get; set; }

    public DateTime TransactionDate { get; set; }
    public string? Description { get; set; }
    public string? Note { get; set; }
}

/// <summary>Kết quả một lần chuyển tiền: hai vế đã ghi.</summary>
public class TransferDto
{
    public Guid TransferGroupId { get; set; }
    public TransactionDto Outgoing { get; set; } = new();
    public TransactionDto Incoming { get; set; } = new();
}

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

/// <summary>
/// Tổng thu/chi của một phạm vi bất kỳ (một ví hoặc mọi ví, một khoảng ngày hoặc toàn bộ
/// lịch sử). Tách khỏi overview vì màn hình sổ giao dịch không bị bó theo tháng.
/// </summary>
public class TransactionTotalsDto
{
    public string Currency { get; set; } = "VND";
    public decimal TotalIncome { get; set; }
    public decimal TotalExpense { get; set; }
    public decimal NetAmount { get; set; }

    /// <summary>Số giao dịch trong phạm vi, gồm cả hai vế chuyển tiền.</summary>
    public int TransactionCount { get; set; }
}

public class CategorySpendingDto
{
    public Guid CategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public string? CategoryIcon { get; set; }
    public string? CategoryColor { get; set; }
    public decimal Amount { get; set; }

    /// <summary>Tỷ trọng trên tổng chi của tháng, làm tròn 2 chữ số.</summary>
    public decimal Percent { get; set; }
}
