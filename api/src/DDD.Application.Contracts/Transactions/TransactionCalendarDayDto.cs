namespace DDD.Transactions;

public class TransactionCalendarDayDto
{
    /// <summary>Ngày theo giờ Việt Nam.</summary>
    public DateOnly Date { get; set; }

    public int TransactionCount { get; set; }

    /// <summary>Tiền vào trừ tiền ra. Null khi ngày này chỉ có khoản bằng loại tiền khác.</summary>
    public decimal? Net { get; set; }

    /// <summary>Tổng số dư các ví cuối ngày. Null với ngày chưa tới.</summary>
    public decimal? EndBalance { get; set; }
}
