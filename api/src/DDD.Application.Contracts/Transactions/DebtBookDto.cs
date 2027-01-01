namespace DDD.Transactions;

public class DebtBookDto
{
    public List<DebtTotalDto> Totals { get; set; } = [];

    /// <summary>Khoản có hạn gần nhất đứng đầu.</summary>
    public List<DebtDto> Debts { get; set; } = [];

    /// <summary>Số khoản vay/nợ chưa ghi tên người, nên không nằm trong <see cref="Debts"/>.</summary>
    public int UnnamedCount { get; set; }
}
