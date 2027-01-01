namespace DDD.Transactions;

/// <param name="Net">Dương = họ nợ mình, âm = mình nợ họ, 0 = đã xong.</param>
/// <param name="DueDate">Hạn gần nhất trong những khoản còn chưa trả hết.</param>
/// <param name="WalletId">Ví của khoản gần nhất, để điền sẵn khi ghi khoản trả.</param>
public record DebtBalance(string Name, string Currency, decimal Net, DateTime? DueDate, Guid WalletId)
{
    /// <summary>"Lan", "lan " và "LAN" là một người.</summary>
    public static string KeyOf(string? name) =>
        string.Join(' ', (name ?? string.Empty).ToLowerInvariant()
            .Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));

    /// <summary>
    /// Còn nợ nhau bao nhiêu với từng người, tách riêng từng loại tiền. Phải ra cùng số với
    /// <c>FinanceCalculator.debts</c> bên app.
    ///
    /// Chỉ cần chiều tiền chứ không cần biết "cho vay" hay "trả nợ": đưa cho họ nhiều hơn nhận
    /// về thì họ nợ mình, và ngược lại.
    /// </summary>
    public static List<DebtBalance> Of(IEnumerable<DebtRow> rows) =>
        rows.Where(r => KeyOf(r.Counterparty).Length > 0)
            .GroupBy(r => (KeyOf(r.Counterparty), r.Currency))
            .Select(g => OfPerson(g.OrderBy(r => r.Date).ToList()))
            .OrderBy(d => d.DueDate ?? DateTime.MaxValue)
            .ThenByDescending(d => Math.Abs(d.Net))
            .ToList();

    private static DebtBalance OfPerson(List<DebtRow> rows)
    {
        var net = -rows.Sum(r => r.Type.BalanceSign() * r.Amount);
        var last = rows[^1];

        return new DebtBalance(last.Counterparty!.Trim(), last.Currency, net, NearestDue(rows, net), last.WalletId);
    }

    /// <summary>Khoản cũ được trả trước: đã trả đủ khoản tháng 1 thì hạn của nó không còn nghĩa nữa.</summary>
    private static DateTime? NearestDue(List<DebtRow> rows, decimal net)
    {
        if (net == 0) return null;

        var direction = net > 0 ? TransactionType.DebtOut : TransactionType.Debt;
        var paid = rows.Where(r => r.Type != direction).Sum(r => r.Amount);
        DateTime? nearest = null;

        foreach (var row in rows.Where(r => r.Type == direction))
        {
            if (paid >= row.Amount)
            {
                paid -= row.Amount;
                continue;
            }

            paid = 0;
            if (row.DueDate < (nearest ?? DateTime.MaxValue)) nearest = row.DueDate;
        }

        return nearest;
    }
}
