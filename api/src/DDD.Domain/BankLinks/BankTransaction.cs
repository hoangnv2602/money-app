namespace DDD.BankLinks;

/// <summary>Một biến động số dư chờ người dùng xem lại. Chưa phải giao dịch trong sổ.</summary>
public class BankTransaction
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid BankLinkId { get; set; }
    public BankLink? BankLink { get; set; }

    /// <summary>Mã bên gửi; cùng một khoản có thể được gửi nhiều lần.</summary>
    public string ExternalId { get; set; } = string.Empty;

    public string BankName { get; set; } = string.Empty;
    public bool IsIncome { get; set; }
    public decimal Amount { get; set; }
    public DateTime OccurredAt { get; set; }
    public string Content { get; set; } = string.Empty;

    /// <summary>Đã ghi vào sổ hoặc đã bỏ qua. Giữ dòng lại để lần gửi sau không hiện lên nữa.</summary>
    public DateTime? HandledAt { get; set; }
}
