namespace DDD.BankLinks;

/// <summary>Nội dung SePay gửi; tên trường theo tài liệu của họ.</summary>
public class SepayWebhookRequest
{
    public long Id { get; set; }
    public string? Gateway { get; set; }

    /// <summary>"yyyy-MM-dd HH:mm:ss", giờ Việt Nam.</summary>
    public string? TransactionDate { get; set; }

    public string? Content { get; set; }

    /// <summary>"in" hoặc "out".</summary>
    public string? TransferType { get; set; }

    public decimal TransferAmount { get; set; }
}
