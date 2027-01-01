using DDD.Categories;
using DDD.Common;
using DDD.Localization;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.Budgets;

/// <summary>
/// Ngân sách thuộc về người dùng, không thuộc ví. Số đã tiêu luôn tính từ giao dịch
/// nên không bao giờ lệch với thực tế.
/// </summary>
public class BudgetService : IBudgetService
{
    private const string FallbackCurrency = "VND";

    /// <summary>
    /// Trần số kỳ bù cho một ngân sách lặp lại trong một lần chạy job — cùng lý do với
    /// <c>RecurringRuleService.MaxCatchUpOccurrences</c>: chặn vòng lặp vô hạn nếu dữ
    /// liệu hỏng, và tránh sinh hàng loạt kỳ một lúc khi job không chạy trong thời gian dài.
    /// </summary>
    private const int MaxCatchUpOccurrences = 60;

    private const int MaxCategories = 50;

    private readonly IBudgetRepository _budgetRepository;
    private readonly ITransactionRepository _transactionRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly ResourceGuard _guard;

    public BudgetService(
        IBudgetRepository budgetRepository,
        ITransactionRepository transactionRepository,
        IWalletRepository walletRepository,
        ResourceGuard guard)
    {
        _budgetRepository = budgetRepository;
        _transactionRepository = transactionRepository;
        _walletRepository = walletRepository;
        _guard = guard;
    }

    public async Task<List<BudgetDto>> GetMineAsync()
    {
        var customerId = _guard.RequireCustomerId();
        var budgets = (await _budgetRepository.GetByCustomerIdAsync(customerId)).ToList();
        return await MapWithSpentAsync(budgets);
    }

    public async Task<List<BudgetDto>> GetForDateAsync(DateTime date, Guid? walletId = null)
    {
        var customerId = _guard.RequireCustomerId();
        EnsureHasTimeZone(date, nameof(date));

        if (walletId.HasValue)
            await _guard.EnsureWalletAsync(walletId.Value);

        // Chỉ đọc, không sinh kỳ ở đây: trước đây mỗi lượt GET với ngày xa trong tương lai
        // ghi thêm tới 60 ngân sách, và hai lượt GET song song tạo ra kỳ trùng nhau. Xem
        // trước kỳ chưa tới là việc của client (xem BudgetProjection bên app).
        //
        // Cắt về ngày: EndDate là mốc 00:00 của ngày cuối kỳ nên so với một mốc giữa ngày
        // thì ngân sách biến mất ngay trong ngày cuối cùng của chính nó.
        var budgets = (await _budgetRepository.GetActiveForDateAsync(customerId, date.Date, walletId)).ToList();
        return await MapWithSpentAsync(budgets);
    }

    public async Task<BudgetDto?> GetByIdAsync(Guid id)
    {
        var budget = await _budgetRepository.GetByIdAsync(id);
        if (budget == null) return null;

        _guard.EnsureCustomer(budget.CustomerId);

        var spent = await _transactionRepository.GetSpentAmountAsync(budget, _guard.Zone);

        return MapBudgetToDto(budget, spent);
    }

    public async Task<BudgetDto> CreateAsync(CreateBudgetRequest request)
    {
        var customerId = _guard.RequireCustomerId();

        if (request.Amount <= 0)
            throw new ArgumentException(Lang.Pick("Hạn mức ngân sách phải lớn hơn 0.", "Budget limit must be greater than 0."));

        if (request.WalletId.HasValue)
            await _guard.EnsureWalletAsync(request.WalletId.Value);

        // Gửi lại thao tác đã thành công thì trả lại bản ghi cũ. Phải kiểm trước bước
        // báo trùng bên dưới: lần gửi lại nào cũng "trùng" với chính nó, mà báo lỗi
        // trùng thì hàng đợi ngoại tuyến kẹt lại vĩnh viễn ở thao tác đó.
        if (request.Id.HasValue)
        {
            var existing = await _budgetRepository.GetByIdAsync(request.Id.Value);
            if (existing != null)
            {
                _guard.EnsureCustomer(existing.CustomerId);
                return MapBudgetToDto(existing, await _transactionRepository.GetSpentAmountAsync(existing, _guard.Zone));
            }
        }

        var (periodType, startDate, endDate) = ResolvePeriod(request);
        var currency = await ResolveCurrencyAsync(customerId, request.WalletId, request.Currency);

        var categoryIds = ResolveCategories(request);

        var budget = new Budget
        {
            Id = request.Id ?? Guid.NewGuid(),
            CustomerId = customerId,
            WalletId = request.WalletId,
            Name = request.Name,
            Currency = currency,
            Amount = request.Amount,
            PeriodType = periodType,
            StartDate = startDate,
            EndDate = endDate,
            IsRecurring = request.IsRecurring,
            CategoryId = categoryIds.Count > 0 ? categoryIds[0] : null,
            ExtraCategoryIds = categoryIds.Skip(1).ToList(),
            IsRemaining = request.IsRemaining,
            IsActive = true
        };

        // Báo lỗi rõ ràng thay vì để hai ngân sách âm thầm chồng kỳ lên nhau.
        var overlap = await _budgetRepository.FindOverlappingAsync(budget, startDate, endDate);
        if (overlap != null)
            throw new InvalidOperationException(
                Lang.Pick(
                    $"Đã có ngân sách \"{overlap.Name}\" ({currency}) trùng danh mục trong khoảng {Lang.Date(overlap.StartDate)} - {Lang.Date(overlap.EndDate)}.",
                    $"The budget \"{Lang.Name(overlap.Name)}\" ({currency}) already covers the same categories during {Lang.Date(overlap.StartDate)} - {Lang.Date(overlap.EndDate)}."));

        var spent = await _transactionRepository.GetSpentAmountAsync(budget, _guard.Zone);

        // Người dùng đang nhìn thẳng vào con số này lúc đặt hạn mức, báo lại thì thừa.
        budget.AlertedLevel = budget.AlertLevelFor(spent);
        await _budgetRepository.AddAsync(budget);

        return MapBudgetToDto(budget, spent);
    }

    public async Task<BudgetDto> UpdateAsync(Guid id, UpdateBudgetRequest request)
    {
        var budget = await _budgetRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ngân sách.", "Budget not found."));

        _guard.EnsureCustomer(budget.CustomerId);

        if (request.Name != null) budget.Name = request.Name;
        if (request.Amount.HasValue)
        {
            if (request.Amount.Value <= 0)
                throw new ArgumentException(Lang.Pick(
                    "Hạn mức ngân sách phải lớn hơn 0.",
                    "Budget limit must be greater than 0."));

            budget.Amount = request.Amount.Value;
        }
        if (request.IsActive.HasValue) budget.IsActive = request.IsActive.Value;
        if (request.IsRecurring.HasValue) budget.IsRecurring = request.IsRecurring.Value;

        var spent = await _transactionRepository.GetSpentAmountAsync(budget, _guard.Zone);

        // Hạn mức mới thì mức đã báo cũng phải theo: nâng hạn mức mà giữ dấu cũ là lần chạm
        // ngưỡng kế tiếp im lặng.
        if (request.Amount.HasValue) budget.AlertedLevel = budget.AlertLevelFor(spent);

        budget.UpdatedAt = DateTime.UtcNow;
        await _budgetRepository.UpdateAsync(budget);

        return MapBudgetToDto(budget, spent);
    }

    public async Task DeleteAsync(Guid id)
    {
        var budget = await _budgetRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ngân sách.", "Budget not found."));

        _guard.EnsureCustomer(budget.CustomerId);
        await _budgetRepository.DeleteAsync(id);
    }

    /// <summary>
    /// Sinh kỳ kế tiếp cho ngân sách lặp lại đã hết kỳ. Job nền
    /// (<c>PushNotificationSchedulerService</c>) gọi mỗi phút.
    ///
    /// An toàn khi chạy trùng: mỗi ngân sách chỉ sinh kỳ kế tiếp một lần nhờ
    /// <see cref="Budget.HasRecurredForward"/> — job chạy lại sau khi lỗi giữa chừng sẽ
    /// bỏ qua phần đã sinh thay vì tạo trùng.
    /// </summary>
    public async Task ProcessRecurringBudgetsInternalAsync()
    {
        // Kỳ mới được sinh ngay trong ngày cuối của kỳ cũ (EndDate là 00:00 UTC) — cố ý:
        // người dùng ở UTC+7 bước sang ngày mới sớm hơn UTC bảy tiếng, đợi hết ngày theo
        // UTC thì tới 7 giờ sáng mùng 1 họ vẫn chưa có ngân sách tháng.
        var now = DateTime.UtcNow;
        var dueBudgets = await _budgetRepository.GetDueForRecurrenceAsync(now);

        foreach (var budget in dueBudgets)
        {
            var current = budget;
            var safety = 0;

            while (current.IsRecurring && !current.HasRecurredForward
                && current.EndDate < now && safety++ < MaxCatchUpOccurrences)
            {
                var (nextStart, nextEnd) = current.CalculateNextPeriod();

                // Job chạy trùng hoặc chạy lại sau lỗi giữa chừng có thể đã tạo kỳ này rồi.
                var existing = await _budgetRepository.FindOverlappingAsync(current, nextStart, nextEnd);

                Budget next;
                if (existing != null)
                {
                    next = existing;
                }
                else
                {
                    next = new Budget
                    {
                        CustomerId = current.CustomerId,
                        WalletId = current.WalletId,
                        Name = current.Name,
                        Currency = current.Currency,
                        Amount = current.Amount,
                        PeriodType = current.PeriodType,
                        StartDate = nextStart,
                        EndDate = nextEnd,
                        IsRecurring = current.IsRecurring,
                        CategoryId = current.CategoryId,
                        ExtraCategoryIds = [.. current.ExtraCategoryIds],
                        IsRemaining = current.IsRemaining,
                        IsActive = true
                    };

                    // Một instance khác vừa chèn đúng kỳ này giữa lúc kiểm và lúc ghi: để nó
                    // sinh tiếp, lượt job sau sẽ đánh dấu kỳ cũ qua nhánh existing ở trên.
                    if (!await _budgetRepository.TryAddAsync(next)) break;
                }

                current.HasRecurredForward = true;
                await _budgetRepository.UpdateAsync(current);

                current = next;
            }
        }
    }

    private async Task<List<BudgetDto>> MapWithSpentAsync(List<Budget> budgets)
    {
        if (budgets.Count == 0) return [];

        var spent = await _transactionRepository.GetSpentAmountsAsync(budgets, _guard.Zone);
        return budgets.Select(b => MapBudgetToDto(b, spent.GetValueOrDefault(b.Id))).ToList();
    }

    /// <summary>
    /// Loại tiền của ngân sách: ưu tiên giá trị client gửi, rồi tới tiền của ví được bó,
    /// rồi tới ví mặc định của người dùng. Không suy ra được thì dùng VND.
    /// </summary>
    private async Task<string> ResolveCurrencyAsync(Guid customerId, Guid? walletId, string? requested)
    {
        if (!string.IsNullOrWhiteSpace(requested))
            return requested.Trim().ToUpperInvariant();

        if (walletId.HasValue)
        {
            var wallet = await _walletRepository.GetByIdAsync(walletId.Value);
            if (wallet != null) return wallet.Currency;
        }

        return await _walletRepository.GetMainCurrencyAsync(customerId) ?? FallbackCurrency;
    }

    private static List<Guid> ResolveCategories(CreateBudgetRequest request)
    {
        var ids = (request.CategoryId is { } first ? [first] : Array.Empty<Guid>())
            .Concat(request.ExtraCategoryIds ?? [])
            .Distinct()
            .ToList();

        if (request.IsRemaining && ids.Count > 0)
            throw new ArgumentException(Lang.Pick(
                "Ngân sách cho các danh mục còn lại thì không chọn danh mục.",
                "A budget for the remaining categories can't have its own categories."));
        if (ids.Count > MaxCategories)
            throw new ArgumentException(Lang.Pick(
                $"Một ngân sách gồm được tối đa {MaxCategories} danh mục.",
                $"A budget can include at most {MaxCategories} categories."));

        return ids;
    }

    /// <summary>
    /// Tính StartDate/EndDate của ngân sách mới. Kỳ theo lịch (tuần/tháng/quý/năm) thì
    /// server tự căn về đúng ranh giới chứa <c>ReferenceDate</c> — không nhận StartDate/
    /// EndDate thô từ client cho các loại này, tránh client tự tính lệch múi giờ hoặc độ
    /// dài tháng. Riêng <see cref="BudgetPeriodType.Custom"/> thì dùng đúng khoảng ngày
    /// client chọn.
    /// </summary>
    private (BudgetPeriodType Type, DateTime Start, DateTime End) ResolvePeriod(CreateBudgetRequest request)
    {
        if (!Enum.IsDefined(typeof(BudgetPeriodType), request.PeriodType))
            throw new ArgumentException(Lang.Pick(
                $"Loại kỳ không hợp lệ: {request.PeriodType}.",
                $"Invalid period type: {request.PeriodType}."));

        var type = (BudgetPeriodType)request.PeriodType;

        if (type == BudgetPeriodType.Custom)
        {
            if (request.StartDate is not { } start || request.EndDate is not { } end)
                throw new ArgumentException(Lang.Pick(
                    "Kỳ tuỳ chỉnh phải có đủ ngày bắt đầu và ngày kết thúc.",
                    "A custom period needs both a start date and an end date."));

            EnsureHasTimeZone(start, nameof(request.StartDate));
            EnsureHasTimeZone(end, nameof(request.EndDate));

            if (end.Date < start.Date)
                throw new ArgumentException(Lang.Pick(
                    "Ngày kết thúc phải sau ngày bắt đầu.",
                    "End date must be after the start date."));

            return (type, start.Date, end.Date);
        }

        var reference = request.ReferenceDate
            ?? _guard.Zone.Today(DateTime.UtcNow).ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc);
        if (request.ReferenceDate.HasValue)
            EnsureHasTimeZone(reference, nameof(request.ReferenceDate));

        var (start2, end2) = type switch
        {
            BudgetPeriodType.Week => WeekRange(reference),
            BudgetPeriodType.Quarter => QuarterRange(reference),
            BudgetPeriodType.Year => YearRange(reference),
            _ => MonthRange(reference, request.MonthStartDay),
        };

        return (type, start2, end2);
    }

    /// <summary>Tuần ISO: thứ Hai tới Chủ nhật, không theo cài đặt hiển thị "ngày đầu tuần" của app.</summary>
    private static (DateTime, DateTime) WeekRange(DateTime reference)
    {
        var dayOfWeek = (int)reference.DayOfWeek; // Chủ nhật = 0 .. Thứ Bảy = 6
        var daysSinceMonday = dayOfWeek == 0 ? 6 : dayOfWeek - 1;
        var start = reference.Date.AddDays(-daysSinceMonday);
        return (start, start.AddDays(6));
    }

    private static (DateTime, DateTime) MonthRange(DateTime reference, int startDay)
    {
        FinancialMonth.EnsureStartDay(startDay);

        var start = new DateTime(reference.Year, reference.Month, startDay, 0, 0, 0, DateTimeKind.Utc);
        if (reference.Day < startDay) start = start.AddMonths(-1);
        return (start, start.AddMonths(1).AddDays(-1));
    }

    private static (DateTime, DateTime) QuarterRange(DateTime reference)
    {
        var quarterStartMonth = ((reference.Month - 1) / 3) * 3 + 1;
        var start = new DateTime(reference.Year, quarterStartMonth, 1, 0, 0, 0, DateTimeKind.Utc);
        return (start, start.AddMonths(3).AddDays(-1));
    }

    private static (DateTime, DateTime) YearRange(DateTime reference)
    {
        var start = new DateTime(reference.Year, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        return (start, start.AddYears(1).AddDays(-1));
    }

    /// <summary>Postgres từ chối DateTime có Kind=Unspecified — báo rõ ngay thay vì để lỗi lưu DB khó hiểu.</summary>
    private static void EnsureHasTimeZone(DateTime value, string paramName)
    {
        if (value.Kind == DateTimeKind.Unspecified)
            throw new ArgumentException(
                Lang.Pick(
                    $"{paramName} phải kèm múi giờ, ví dụ \"2026-08-22T00:00:00Z\".",
                    $"{paramName} must include a time zone, for example \"2026-08-22T00:00:00Z\"."), paramName);
    }

    private static BudgetDto MapBudgetToDto(Budget budget, decimal spentAmount)
    {
        return new BudgetDto
        {
            Id = budget.Id,
            CustomerId = budget.CustomerId,
            WalletId = budget.WalletId,
            WalletName = budget.Wallet?.Name,
            Name = budget.Name,
            Currency = budget.Currency,
            Amount = budget.Amount,
            SpentAmount = spentAmount,
            RemainingAmount = budget.Amount - spentAmount,
            UsagePercent = budget.Amount == 0
                ? 0
                : Math.Round(spentAmount / budget.Amount * 100, 2),
            PeriodType = (int)budget.PeriodType,
            PeriodTypeName = budget.PeriodType.DisplayName(),
            StartDate = budget.StartDate,
            EndDate = budget.EndDate,
            IsRecurring = budget.IsRecurring,
            CategoryId = budget.CategoryId,
            CategoryName = budget.Category?.Name,
            ExtraCategoryIds = budget.ExtraCategoryIds,
            IsRemaining = budget.IsRemaining,
            IsActive = budget.IsActive,
            CreatedAt = budget.CreatedAt
        };
    }
}
