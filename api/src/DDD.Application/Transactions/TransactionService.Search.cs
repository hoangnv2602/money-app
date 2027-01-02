using DDD.Common;
using DDD.Localization;

namespace DDD.Transactions;

public partial class TransactionService
{
    private const int MaxKeywordLength = 100;

    public async Task<PagedResult<TransactionDto>> SearchAsync(
        SearchTransactionsRequest request, int page = 1, int pageSize = 50)
    {
        var (items, total) = await _transactionRepository.SearchAsync(
            await BuildFilterAsync(request), page, pageSize);

        return new PagedResult<TransactionDto>(await MapAsync(items.ToList()), page, pageSize, total);
    }

    public async Task<TransactionSearchTotalsDto> GetSearchTotalsAsync(SearchTransactionsRequest request)
    {
        var rows = await _transactionRepository.GetSearchTotalsAsync(await BuildFilterAsync(request));

        var primary = await ResolveCurrencyAsync(await ResolveScopeAsync(request.WalletId), null);

        bool Counts(CashFlowRow row) => !row.Excluded && !row.Type.IsTransfer() && !row.Type.IsAdjustment();

        return new TransactionSearchTotalsDto
        {
            TransactionCount = rows.Sum(r => r.Count),
            HasUncounted = rows.Any(r => !Counts(r)),
            Totals = CurrencyTotals.Of(rows.Where(Counts).Select(r => (r.Currency, r.Type, r.Amount)), primary)
        };
    }

    public async Task<TransactionCalendarDto> GetCalendarAsync(int month, int year, Guid? walletId = null)
    {
        if (month is < 1 or > 12) throw new ArgumentException(Lang.Pick(
            "Tháng phải nằm trong khoảng 1-12.",
            "Month must be between 1 and 12."));
        if (year is < 2000 or > 2100) throw new ArgumentException(Lang.Pick(
            "Năm phải nằm trong khoảng 2000-2100.",
            "Year must be between 2000 and 2100."));

        var customerId = await ResolveScopeAsync(walletId);
        var currency = await ResolveCurrencyAsync(customerId, walletId);

        var firstDay = new DateOnly(year, month, 1);
        var from = _guard.Zone.StartUtc(firstDay);
        var flows = await _transactionRepository.GetDailyFlowAsync(
            customerId, walletId, from, _guard.Zone.StartUtc(firstDay.AddMonths(1)), _guard.Zone);

        var balance = await GetInitialBalanceAsync(customerId, walletId, currency)
            + await _transactionRepository.GetNetBeforeAsync(customerId, walletId, currency, from);
        var today = _guard.Zone.Today(DateTime.UtcNow);
        var days = new List<TransactionCalendarDayDto>();

        foreach (var day in flows.GroupBy(f => f.Day).OrderBy(g => g.Key))
        {
            var counted = day.Where(f => f.Currency == currency).ToList();
            var net = counted.Sum(f => f.Type.BalanceSign() * f.Amount);
            balance += net;

            days.Add(new TransactionCalendarDayDto
            {
                Date = day.Key,
                TransactionCount = day.Sum(f => f.Count),
                Net = counted.Count == 0 ? null : net,
                EndBalance = day.Key > today ? null : balance
            });
        }

        return new TransactionCalendarDto
        {
            Currency = currency,
            Days = days,
            HasOtherCurrency = flows.Any(f => f.Currency != currency)
        };
    }

    private async Task<decimal> GetInitialBalanceAsync(Guid customerId, Guid? walletId, string currency) =>
        (await _walletRepository.GetByCustomerIdAsync(customerId))
            .Where(w => w.Currency == currency && (walletId == null || w.Id == walletId))
            .Sum(w => w.InitialBalance);

    private async Task<TransactionSearchFilter> BuildFilterAsync(SearchTransactionsRequest request)
    {
        var walletId = request.WalletId ?? await GetSharedEventWalletAsync(request.EventId);
        var customerId = await ResolveScopeAsync(walletId);

        if (request.Keyword?.Trim().Length > MaxKeywordLength)
            throw new ArgumentException(Lang.Pick(
                $"Từ khoá không được dài quá {MaxKeywordLength} ký tự.",
                $"Search text can't be longer than {MaxKeywordLength} characters."));
        if (request.MinAmount > request.MaxAmount)
            throw new ArgumentException(Lang.Pick(
                "Số tiền từ phải nhỏ hơn hoặc bằng số tiền đến.",
                "The minimum amount can't be greater than the maximum amount."));
        if (request.EndDate < request.StartDate)
            throw new ArgumentException(Lang.Pick(
                "Ngày kết thúc phải từ ngày bắt đầu trở đi.",
                "End date can't be before the start date."));

        return new TransactionSearchFilter(customerId)
        {
            WalletId = walletId,
            EventId = request.EventId,
            CategoryId = request.CategoryId,
            Types = ParseSearchType(request.Type),
            MinAmount = request.MinAmount,
            MaxAmount = request.MaxAmount,
            StartDate = request.StartDate,
            EndDate = request.EndDate,
            Keyword = request.Keyword
        };
    }

    /// <summary>Sự kiện của người khác thì chỉ xem được trong ví họ chia sẻ; null = sự kiện của mình.</summary>
    private async Task<Guid?> GetSharedEventWalletAsync(Guid? eventId)
    {
        if (eventId is not { } id || await _eventRepository.GetByIdAsync(id) is not { } found) return null;
        return found.CustomerId == _guard.ViewerId ? null : found.WalletId;
    }

    private static TransactionType[]? ParseSearchType(string? type) => type switch
    {
        null or "" => null,
        "income" => [TransactionType.Income],
        "expense" => [TransactionType.Expense],
        "debt" => [TransactionType.Debt, TransactionType.DebtOut],
        "transfer" => [TransactionType.TransferIn, TransactionType.TransferOut],
        _ => throw new ArgumentException(Lang.Pick($"Loại giao dịch không hợp lệ: {type}.", $"Invalid transaction type: {type}."))
    };
}
