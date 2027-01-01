namespace DDD.Payments;

public class TransferInfoDto
{
    /// <summary>Null khi công ty chưa mở bán bằng chuyển khoản.</summary>
    public BankAccountDto? BankAccount { get; set; }

    /// <summary>Đơn gần nhất của khách, null khi chưa mua lần nào.</summary>
    public TransferOrderDto? LatestOrder { get; set; }

    /// <summary>Nội dung mã QR của đơn đang chờ chuyển tiền, client chỉ việc vẽ ra. Null khi không có gì để quét.</summary>
    public string? QrContent { get; set; }
}
