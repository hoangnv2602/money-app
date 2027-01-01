namespace DDD.Assistant;

/// <summary>Những gì đọc được từ ảnh, để điền sẵn form. Chỗ nào không đọc ra thì để null.</summary>
public class ReceiptDto
{
    public decimal? Amount { get; set; }

    /// <summary>Loại tiền trên hoá đơn; khác loại tiền của ví thì client phải nói ra.</summary>
    public string? Currency { get; set; }

    public DateOnly? Date { get; set; }
    public string? Merchant { get; set; }
    public Guid? CategoryId { get; set; }
}
