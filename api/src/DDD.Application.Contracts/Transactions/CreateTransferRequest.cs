namespace DDD.Transactions;

/// <summary>Chuyển tiền giữa hai ví của cùng một người dùng.</summary>
public class CreateTransferRequest
{
    /// <summary>
    /// Id hai vế do client sinh khi ghi lúc mất mạng: gửi lại cùng id thì nhận lại đúng cặp cũ
    /// chứ không chuyển lần thứ hai. Phải có cả hai hoặc không có cái nào.
    /// </summary>
    public Guid? OutgoingId { get; set; }

    /// <inheritdoc cref="OutgoingId"/>
    public Guid? IncomingId { get; set; }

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
