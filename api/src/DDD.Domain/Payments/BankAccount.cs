namespace DDD.Payments;

/// <summary>Tài khoản công ty nhận tiền mua gói. Cả hệ thống chỉ có một dòng.</summary>
public class BankAccount
{
    public static readonly Guid SingletonId = new("b0000000-0000-0000-0000-000000000001");

    public Guid Id { get; set; } = SingletonId;
    public string BankName { get; set; } = string.Empty;

    /// <summary>Mã ngân hàng sáu số của NAPAS, để dựng mã QR. Null thì khách chỉ thấy thông tin dạng chữ.</summary>
    public string? BankBin { get; set; }

    public string AccountNumber { get; set; } = string.Empty;
    public string AccountName { get; set; } = string.Empty;

    /// <summary>Tắt thì web không bán gói nữa; đơn đã tạo vẫn xem và xử lý được.</summary>
    public bool IsEnabled { get; set; }

    public DateTime UpdatedAt { get; set; }

    /// <summary>Ai đổi tài khoản nhận tiền là câu phải trả lời được.</summary>
    public Guid? UpdatedBy { get; set; }
}
