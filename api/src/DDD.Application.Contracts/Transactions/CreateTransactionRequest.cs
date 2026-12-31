namespace DDD.Transactions;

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

    /// <summary>
    /// Bắt buộc với giao dịch thường (Thu nhập/Chi tiêu/Vay-nợ). Null với giao dịch điều
    /// chỉnh số dư — điều chỉnh không thuộc danh mục nào, giống hai vế chuyển ví.
    /// </summary>
    public Guid? CategoryId { get; set; }

    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }

    /// <summary>
    /// Nhận 1=Income, 2=Expense, 3=Debt, 6=DebtOut, hoặc 7/8=điều chỉnh số dư (tăng/giảm).
    /// Chuyển tiền dùng endpoint riêng.
    /// </summary>
    public int TransactionType { get; set; }

    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }

    /// <summary>Người vay hoặc cho vay. Bị bỏ qua nếu không phải khoản vay/nợ.</summary>
    public string? Counterparty { get; set; }

    /// <summary>Ngày hẹn trả. Bị bỏ qua nếu không phải khoản vay/nợ.</summary>
    public DateTime? DueDate { get; set; }

    /// <summary>Không tính vào báo cáo, ngân sách và tổng thu/chi; số dư ví vẫn tính.</summary>
    public bool ExcludeFromReport { get; set; }

    /// <summary>Bị bỏ qua nếu sự kiện không còn hoặc không phải của chủ ví.</summary>
    public Guid? EventId { get; set; }

    /// <summary>
    /// Hoá đơn được trả bằng giao dịch này, kèm hạn của kỳ được trả. Bị bỏ qua nếu hoá đơn không còn
    /// hoặc kỳ đó đã trả: tiền đã chi thật thì giao dịch vẫn phải được ghi.
    /// </summary>
    public Guid? BillId { get; set; }
    public DateTime? BillDueDate { get; set; }
}
