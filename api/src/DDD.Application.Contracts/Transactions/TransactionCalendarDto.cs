namespace DDD.Transactions;

public class TransactionCalendarDto
{
    /// <summary>Loại tiền của <see cref="TransactionCalendarDayDto.Net"/> và số dư cuối ngày.</summary>
    public string Currency { get; set; } = string.Empty;

    /// <summary>Chỉ gồm những ngày có giao dịch, tăng dần.</summary>
    public List<TransactionCalendarDayDto> Days { get; set; } = [];

    /// <summary>Trong tháng có khoản bằng loại tiền khác, không nằm trong <c>Net</c>.</summary>
    public bool HasOtherCurrency { get; set; }
}
