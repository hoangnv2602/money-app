using DDD.Categories;
using DDD.Common;
using DDD.Localization;

namespace DDD.Transactions;

public partial class TransactionService
{
    private const int MaxReportDays = 366 * 20;
    private const int MaxCashFlowPeriods = 62;

    public async Task<ReportDto> GetReportAsync(ReportRequest request)
    {
        EnsureReportRange(request.From, request.To);

        var customerId = await ResolveScopeAsync(request.WalletId);
        var currency = await ResolveCurrencyAsync(customerId, request.WalletId);
        var from = _guard.Zone.StartUtc(request.From);
        var before = _guard.Zone.StartUtc(request.To.AddDays(1));

        var rows = await _transactionRepository.GetReportRowsAsync(
            customerId, currency, from, before, request.WalletId, request.CategoryId);
        var incoming = rows.Where(r => r.Type.BalanceSign() > 0).ToList();
        var outgoing = rows.Where(r => r.Type.BalanceSign() < 0).ToList();
        var income = incoming.Sum(r => r.Amount);
        var expense = outgoing.Sum(r => r.Amount);

        var days = ElapsedDays(request.From, request.To);
        var categories = rows.Count == 0
            ? []
            : (await _categoryRepository.GetVisibleAsync(customerId)).ToDictionary(c => c.Id);
        var wallets = (await _walletRepository.GetByCustomerIdAsync(customerId)).ToList();

        var report = new ReportDto
        {
            Currency = currency,
            HasOtherCurrency = request.WalletId == null && wallets.Any(w => w.Currency != currency),
            TotalIncome = income,
            TotalExpense = expense,
            NetAmount = income - expense,
            AverageDailyIncome = Math.Round(income / days, 2),
            AverageDailyExpense = Math.Round(expense / days, 2),
            Income = Breakdown(incoming, categories, income),
            Expense = Breakdown(outgoing, categories, expense),
            Members = await MembersAsync(rows)
        };

        if (request.CategoryId == null)
        {
            // Xem gộp thì chỉ cộng ví nằm trong tổng, để số cuối kỳ khớp với tổng số dư ở trang chủ.
            var counted = wallets
                .Where(w => request.WalletId == null
                    ? w.Currency == currency && w.IsActive && !w.ExcludeFromTotal
                    : w.Id == request.WalletId)
                .ToList();
            var ids = counted.Select(w => w.Id).ToList();
            var initial = counted.Sum(w => w.InitialBalance);
            var tomorrow = _guard.Zone.StartOfTomorrowUtc(DateTime.UtcNow);

            var opening = initial + await _transactionRepository.GetNetBeforeAsync(ids, Earlier(from, tomorrow));
            var closing = initial + await _transactionRepository.GetNetBeforeAsync(ids, Earlier(before, tomorrow));
            report.OpeningBalance = opening;
            report.ClosingBalance = closing;
            report.OtherChange = closing - opening - report.NetAmount;
        }

        return report;
    }

    public async Task<CashFlowDto> GetCashFlowAsync(CashFlowRequest request)
    {
        var dates = request.Dates;
        if (dates.Count is < 2 or > MaxCashFlowPeriods + 1)
            throw new ArgumentException(Lang.Pick(
                $"Chỉ xem được từ 1 đến {MaxCashFlowPeriods} kỳ một lần.",
                $"You can only view 1 to {MaxCashFlowPeriods} periods at a time."));
        if (dates.Zip(dates.Skip(1)).Any(pair => pair.First >= pair.Second))
            throw new ArgumentException(Lang.Pick("Các mốc thời gian phải tăng dần.", "The dates must be in increasing order."));
        EnsureReportRange(dates[0], dates[^1]);

        var customerId = await ResolveScopeAsync(request.WalletId);
        var currency = await ResolveCurrencyAsync(customerId, request.WalletId);
        var rows = await _transactionRepository.GetCashFlowAsync(
            customerId, currency, _guard.Zone.StartUtc(dates[0]), _guard.Zone.StartUtc(dates[^1]), _guard.Zone,
            request.WalletId, request.CategoryId);

        var periods = dates.Zip(dates.Skip(1), (from, next) =>
        {
            var inside = rows.Where(r => r.Day >= from && r.Day < next).ToList();
            return new CashFlowPeriodDto
            {
                From = from,
                To = next.AddDays(-1),
                Income = inside.Where(r => r.Type.BalanceSign() > 0).Sum(r => r.Amount),
                Expense = inside.Where(r => r.Type.BalanceSign() < 0).Sum(r => r.Amount)
            };
        }).ToList();

        var today = _guard.Zone.Today(DateTime.UtcNow);
        // Bỏ các kỳ trước lần ghi đầu tiên: mới dùng app hai tháng mà chia cho sáu là ra con số vô nghĩa.
        var started = Math.Max(1, periods
            .SkipWhile(p => p is { Income: 0, Expense: 0 })
            .Count(p => p.From <= today));

        return new CashFlowDto
        {
            Currency = currency,
            Periods = periods,
            AverageIncome = Math.Round(periods.Sum(p => p.Income) / started, 2),
            AverageExpense = Math.Round(periods.Sum(p => p.Expense) / started, 2)
        };
    }

    private static DateTime Earlier(DateTime a, DateTime b) => a < b ? a : b;

    private static void EnsureReportRange(DateOnly from, DateOnly to)
    {
        if (from.Year < 2000 || to.Year > 2100)
            throw new ArgumentException(Lang.Pick("Năm phải nằm trong khoảng 2000-2100.", "Year must be between 2000 and 2100."));
        if (to < from)
            throw new ArgumentException(Lang.Pick(
                "Ngày kết thúc phải từ ngày bắt đầu trở đi.",
                "End date can't be before the start date."));
        if (to.DayNumber - from.DayNumber > MaxReportDays)
            throw new ArgumentException(Lang.Pick("Khoảng thời gian quá dài.", "The date range is too long."));
    }

    /// <summary>Kỳ đang diễn ra thì đếm tới hôm nay; kỳ đã qua, hoặc chưa tới, thì trọn kỳ.</summary>
    private int ElapsedDays(DateOnly from, DateOnly to)
    {
        var today = _guard.Zone.Today(DateTime.UtcNow);
        var last = today >= from && today < to ? today : to;
        return last.DayNumber - from.DayNumber + 1;
    }

    private static List<ReportCategoryDto> Breakdown(
        IReadOnlyCollection<ReportRow> rows, IReadOnlyDictionary<Guid, Category> categories, decimal total)
    {
        Guid? TopOf(Guid? id) =>
            id is { } value && categories.TryGetValue(value, out var category) ? category.ParentCategoryId ?? id : id;

        ReportCategoryDto Line(Guid? id, IEnumerable<ReportRow> group)
        {
            var category = id is { } value ? categories.GetValueOrDefault(value) : null;
            var amount = group.Sum(r => r.Amount);
            return new ReportCategoryDto
            {
                CategoryId = id,
                Name = category?.Name ?? (id == null ? Lang.Pick(
                    "Không có danh mục",
                    "No category") : Lang.Pick("Danh mục đã xoá", "Deleted category")),
                Icon = category?.Icon,
                Color = category?.Color,
                Amount = amount,
                Percent = total == 0 ? 0 : Math.Round(amount / total * 100, 2)
            };
        }

        return rows
            .GroupBy(r => TopOf(r.CategoryId))
            .Select(family =>
            {
                var line = Line(family.Key, family);
                if (family.Any(r => r.CategoryId != family.Key))
                    line.Children = family
                        .GroupBy(r => r.CategoryId)
                        .Select(child => Line(child.Key, child))
                        .OrderByDescending(child => child.Amount)
                        .ToList();
                return line;
            })
            .OrderByDescending(line => line.Amount)
            .ToList();
    }

    private async Task<List<ReportMemberDto>> MembersAsync(IReadOnlyCollection<ReportRow> rows)
    {
        var creators = rows.Select(r => r.CreatorId).Distinct().ToList();
        if (creators.Count < 2) return [];

        var viewer = _guard.ViewerId;
        var names = await _customerRepository.GetNamesAsync(creators.Where(id => id != viewer).ToList());

        return rows
            .GroupBy(r => r.CreatorId)
            .Select(group => new ReportMemberDto
            {
                Name = group.Key == viewer
                    ? null
                    : names.GetValueOrDefault(group.Key, TransactionCreators.DeletedAccountName),
                Income = group.Where(r => r.Type.BalanceSign() > 0).Sum(r => r.Amount),
                Expense = group.Where(r => r.Type.BalanceSign() < 0).Sum(r => r.Amount)
            })
            .OrderByDescending(member => member.Expense)
            .ToList();
    }
}
