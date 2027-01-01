using DDD.Common;

namespace DDD.Transactions;

public partial class TransactionService
{
    public async Task<DebtBookDto> GetDebtBookAsync()
    {
        var now = DateTime.UtcNow;
        var primary = await ResolveCurrencyAsync(_guard.RequireCustomerId(), null);
        var rows = await _transactionRepository.GetDebtRowsAsync(_guard.RequireCustomerId(), now);
        var debts = DebtBalance.Of(rows);
        var today = _guard.Zone.Today(now);

        return new DebtBookDto
        {
            UnnamedCount = rows.Count(r => DebtBalance.KeyOf(r.Counterparty).Length == 0),
            Totals = debts
                .Where(d => d.Net != 0)
                .GroupBy(d => d.Currency)
                .Select(g => new DebtTotalDto
                {
                    Currency = g.Key,
                    OwedToMe = g.Where(d => d.Net > 0).Sum(d => d.Net),
                    IOwe = -g.Where(d => d.Net < 0).Sum(d => d.Net)
                })
                .OrderByDescending(t => t.Currency == primary)
                .ThenBy(t => t.Currency)
                .ToList(),
            Debts = debts
                .Select(d => new DebtDto
                {
                    Name = d.Name,
                    Currency = d.Currency,
                    Net = d.Net,
                    DueDate = d.DueDate,
                    DaysUntilDue = d.DueDate is { } due ? DateOnly.FromDateTime(due).DayNumber - today.DayNumber : null,
                    WalletId = d.WalletId
                })
                .ToList()
        };
    }

    public async Task<List<TransactionDto>> GetDebtTransactionsAsync(string? name, string? currency)
    {
        var key = DebtBalance.KeyOf(name);
        var transactions = (await _transactionRepository.GetDebtTransactionsAsync(_guard.RequireCustomerId()))
            .Where(t => DebtBalance.KeyOf(t.Counterparty) == key
                && (string.IsNullOrEmpty(currency) || t.Wallet?.Currency == currency))
            .ToList();

        return await MapAsync(transactions);
    }
}
