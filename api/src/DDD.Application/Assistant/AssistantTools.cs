using System.Globalization;
using System.Text.Encodings.Web;
using System.Text.Json;
using DDD.Abstractions.Infrastructure;
using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.Assistant;

/// <summary>
/// Những số liệu trợ lý được xem. Chỉ có đọc, không có ghi: ghi chú giao dịch có thể do người khác trong ví chung
/// viết, nên không được để một câu chữ trong đó khiến trợ lý làm thay đổi sổ sách.
///
/// Mọi con số lấy từ các service sẵn có để câu trả lời khớp với màn hình; trợ lý không tự cộng lại.
/// </summary>
public class AssistantTools
{
    private const int MaxRows = 50;

    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web)
    {
        // Để nguyên chữ tiếng Việt, không thì mỗi dấu thành \uXXXX và tốn gấp mấy lần token.
        Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping
    };

    private static readonly object Date = new { type = "string", description = "YYYY-MM-DD" };

    private readonly ITransactionService _transactions;
    private readonly IWalletService _wallets;
    private readonly IBudgetService _budgets;
    private readonly ICategoryService _categories;
    private readonly ResourceGuard _guard;

    public AssistantTools(
        ITransactionService transactions, IWalletService wallets, IBudgetService budgets, ICategoryService categories,
        ResourceGuard guard)
    {
        _transactions = transactions;
        _wallets = wallets;
        _budgets = budgets;
        _categories = categories;
        _guard = guard;
    }

    public IReadOnlyList<AiTool> All() =>
    [
        new("get_report",
            "Tổng thu, tổng chi và phần theo từng danh mục trong một khoảng ngày, chỉ của một loại tiền. Dùng cho mọi câu "
            + "hỏi \"bao nhiêu\", \"nhiều nhất\", \"so với\". Bỏ trống wallet thì gộp các ví cùng loại tiền với ví mặc định.",
            new Dictionary<string, object>
            {
                ["from"] = Date,
                ["to"] = Date,
                ["wallet"] = new { type = "string", description = "Tên ví" },
                ["category"] = new { type = "string", description = "Tên danh mục, tính cả danh mục con" }
            },
            ReportAsync),
        new("search_transactions",
            $"Tìm giao dịch, trả tổng của mọi kết quả và tối đa {MaxRows} dòng mới nhất. Có thể gồm khoản ghi trước cho ngày sau.",
            new Dictionary<string, object>
            {
                ["keyword"] = new { type = "string", description = "Chữ trong ghi chú" },
                ["from"] = Date,
                ["to"] = Date,
                ["wallet"] = new { type = "string", description = "Tên ví" },
                ["category"] = new { type = "string", description = "Tên danh mục" },
                ["type"] = new { type = "string", @enum = new[] { "income", "expense", "debt", "transfer" } },
                ["min_amount"] = new { type = "number" },
                ["max_amount"] = new { type = "number" }
            },
            SearchAsync),
        new("get_wallets", "Các ví, số dư hiện tại, mục tiêu tiết kiệm và hạn mức thẻ.", NoInput, _ => WalletsAsync()),
        new("get_budgets", "Các ngân sách đang chạy, đã tiêu và còn lại.", NoInput, _ => BudgetsAsync()),
        new("get_debts", "Ai còn nợ mình, mình còn nợ ai, và hạn trả.", NoInput, _ => DebtsAsync())
    ];

    private static readonly IReadOnlyDictionary<string, object> NoInput = new Dictionary<string, object>();

    private async Task<string> ReportAsync(IReadOnlyDictionary<string, JsonElement> input)
    {
        var report = await _transactions.GetReportAsync(new ReportRequest
        {
            From = DayOf(input, "from") ?? throw new ArgumentException("Thiếu from."),
            To = DayOf(input, "to") ?? throw new ArgumentException("Thiếu to."),
            WalletId = await WalletIdAsync(input),
            CategoryId = await CategoryIdAsync(input)
        });

        object Group(ReportCategoryDto c) => new { c.Name, c.Amount, c.Percent, Children = c.Children.Select(x => new { x.Name, x.Amount }) };
        return Write(new
        {
            report.Currency, report.HasOtherCurrency, report.TotalIncome, report.TotalExpense, report.NetAmount,
            report.AverageDailyExpense, Income = report.Income.Select(Group), Expense = report.Expense.Select(Group)
        });
    }

    private async Task<string> SearchAsync(IReadOnlyDictionary<string, JsonElement> input)
    {
        var request = new SearchTransactionsRequest
        {
            Keyword = TextOf(input, "keyword"),
            StartDate = DayOf(input, "from") is { } from ? _guard.Zone.StartUtc(from) : null,
            EndDate = DayOf(input, "to") is { } to ? _guard.Zone.StartUtc(to.AddDays(1)).AddTicks(-1) : null,
            WalletId = await WalletIdAsync(input),
            CategoryId = await CategoryIdAsync(input),
            Type = TextOf(input, "type"),
            MinAmount = NumberOf(input, "min_amount"),
            MaxAmount = NumberOf(input, "max_amount")
        };
        var totals = await _transactions.GetSearchTotalsAsync(request);
        var page = await _transactions.SearchAsync(request, 1, MaxRows);
        var currencies = (await MyWalletsAsync()).ToDictionary(w => w.Id, w => w.Currency);

        return Write(new
        {
            totals.TransactionCount,
            totals.Totals,
            Rows = page.Items.Select(t => new
            {
                Date = _guard.Zone.Local(t.TransactionDate).ToString("yyyy-MM-dd"),
                Type = t.TransactionTypeName, t.Amount, Currency = currencies.GetValueOrDefault(t.WalletId),
                Category = t.CategoryName, Wallet = t.WalletName, t.Note, Person = t.Counterparty
            })
        });
    }

    private async Task<string> WalletsAsync() => Write((await MyWalletsAsync()).Select(w => new
    {
        w.Name, w.Balance, w.Currency, w.ExcludeFromTotal, Archived = !w.IsActive, w.TargetAmount, w.TargetDate,
        w.ProgressPercent, w.CreditLimit, w.AvailableCredit, w.NextDueDate
    }));

    private async Task<string> BudgetsAsync() =>
        Write((await _budgets.GetForDateAsync(
            _guard.Zone.Today(DateTime.UtcNow).ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc))).Select(b => new
        {
            b.Name, b.Currency, b.Amount, b.SpentAmount, b.RemainingAmount, b.UsagePercent, Wallet = b.WalletName,
            From = b.StartDate.ToString("yyyy-MM-dd"), To = b.EndDate.ToString("yyyy-MM-dd")
        }));

    private async Task<string> DebtsAsync() => Write((await _transactions.GetDebtBookAsync()).Debts.Select(d => new
    {
        d.Name, d.Currency, TheyOweMe = Math.Max(d.Net, 0), IOweThem = Math.Max(-d.Net, 0), d.DaysUntilDue
    }));

    /// <summary>Chỉ ví của chính mình: số liệu ví người khác chia sẻ không phải của mình để gửi ra ngoài.</summary>
    private async Task<List<WalletDto>> MyWalletsAsync() =>
        (await _wallets.GetByCustomerIdAsync(_guard.RequireCustomerId())).Where(w => w.SharePermission is null).ToList();

    private async Task<Guid?> WalletIdAsync(IReadOnlyDictionary<string, JsonElement> input) =>
        TextOf(input, "wallet") is { } name
            ? Find(await MyWalletsAsync(), name, w => w.Name, "ví").Id
            : null;

    private async Task<Guid?> CategoryIdAsync(IReadOnlyDictionary<string, JsonElement> input) =>
        TextOf(input, "category") is { } name
            ? Find(await _categories.GetAllCategoriesAsync(), name, c => c.Name, "danh mục").Id
            : null;

    private static T Find<T>(IReadOnlyCollection<T> items, string name, Func<T, string> nameOf, string what) where T : class =>
        items.FirstOrDefault(x => VietnameseText.Fold(nameOf(x)) == VietnameseText.Fold(name))
        ?? throw new ArgumentException($"Không có {what} tên \"{name}\". Đang có: {string.Join("; ", items.Select(nameOf))}.");

    private static string? TextOf(IReadOnlyDictionary<string, JsonElement> input, string name) =>
        input.TryGetValue(name, out var value) && value.ValueKind == JsonValueKind.String
        && value.GetString()!.Trim() is { Length: > 0 } text ? text : null;

    private static decimal? NumberOf(IReadOnlyDictionary<string, JsonElement> input, string name) =>
        input.TryGetValue(name, out var value) && value.ValueKind == JsonValueKind.Number ? value.GetDecimal() : null;

    private static DateOnly? DayOf(IReadOnlyDictionary<string, JsonElement> input, string name) =>
        TextOf(input, name) is not { } text ? null
        : DateOnly.TryParseExact(text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var day) ? day
        : throw new ArgumentException($"{name} phải có dạng YYYY-MM-DD.");

    private static string Write(object value) => JsonSerializer.Serialize(value, Json);
}
