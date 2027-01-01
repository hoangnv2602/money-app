namespace DDD.Transactions;

public class CashFlowRequest
{
    /// <summary>
    /// Các mốc chia kỳ, tăng dần: N mốc cho N-1 kỳ, mỗi kỳ từ một mốc tới trước mốc kế tiếp. Client chia vì chỉ
    /// client biết tháng của người dùng bắt đầu ngày nào.
    /// </summary>
    public List<DateOnly> Dates { get; set; } = [];

    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
}
