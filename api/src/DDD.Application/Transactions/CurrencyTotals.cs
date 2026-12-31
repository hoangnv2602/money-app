namespace DDD.Transactions;

public static class CurrencyTotals
{
    /// <summary>Gom thu, chi theo từng loại tiền, tiền Việt đứng trước.</summary>
    public static List<CurrencyTotalsDto> Of(
        IEnumerable<(string Currency, TransactionType Type, decimal Amount)> rows) =>
        rows.GroupBy(r => r.Currency)
            .Select(g => new CurrencyTotalsDto
            {
                Currency = g.Key,
                Income = g.Where(r => r.Type.BalanceSign() > 0).Sum(r => r.Amount),
                Expense = g.Where(r => r.Type.BalanceSign() < 0).Sum(r => r.Amount)
            })
            .OrderByDescending(t => t.Currency == "VND")
            .ThenBy(t => t.Currency)
            .ToList();
}
