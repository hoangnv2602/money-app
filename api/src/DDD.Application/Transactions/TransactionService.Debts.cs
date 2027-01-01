using DDD.Localization;
using DDD.Notifications;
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

    public async Task<int> RenameDebtPersonAsync(RenameDebtPersonRequest request)
    {
        var customerId = _guard.RequireCustomerId();
        var key = DebtBalance.KeyOf(request.Name);
        var newName = ParseCounterparty(request.NewName);
        if (key.Length == 0 || newName == null)
            throw new ArgumentException(
                Lang.Pick("Hãy nhập tên người vay hoặc cho vay.", "Enter the name of the borrower or lender."));

        var transactions = (await _transactionRepository.GetDebtTransactionsAsync(customerId))
            .Where(t => DebtBalance.KeyOf(t.Counterparty) == key)
            .ToList();
        if (transactions.Count == 0)
            throw new KeyNotFoundException(Lang.Pick("Không tìm thấy giao dịch.", "Transaction not found."));

        foreach (var transaction in transactions)
        {
            transaction.Counterparty = newName;
            transaction.UpdatedAt = DateTime.UtcNow;
        }

        await _transactionRepository.UpdateManyAsync(transactions);
        foreach (var transaction in transactions) QueueNotice(transaction, WalletActivityKind.Updated);

        return transactions.Count;
    }
}
