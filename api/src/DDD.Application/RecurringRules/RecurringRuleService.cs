using DDD.Categories;
using DDD.Common;
using DDD.Localization;
using DDD.Notifications;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.RecurringRules;

public class RecurringRuleService : IRecurringRuleService
{
    /// <summary>
    /// Trần số kỳ bù cho một quy tắc trong một lần chạy. Chặn vòng lặp vô hạn nếu dữ liệu
    /// hỏng (ví dụ NextRunDate nằm ở quá khứ xa) và tránh sinh hàng nghìn giao dịch một lúc.
    /// </summary>
    private const int MaxCatchUpOccurrences = 60;

    private const int BillSoonDays = 7;

    private readonly IRecurringRuleRepository _ruleRepository;
    private readonly ITransactionRepository _transactionRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly ICategoryRepository _categoryRepository;
    private readonly WalletActivityQueue _walletActivity;
    private readonly ResourceGuard _guard;

    public RecurringRuleService(
        IRecurringRuleRepository ruleRepository,
        ITransactionRepository transactionRepository,
        IWalletRepository walletRepository,
        ICategoryRepository categoryRepository,
        WalletActivityQueue walletActivity,
        ResourceGuard guard)
    {
        _ruleRepository = ruleRepository;
        _transactionRepository = transactionRepository;
        _walletRepository = walletRepository;
        _categoryRepository = categoryRepository;
        _walletActivity = walletActivity;
        _guard = guard;
    }

    public async Task<List<RecurringRuleDto>> GetByCustomerIdAsync(Guid customerId)
    {
        _guard.EnsureCustomer(customerId);

        var rules = await _ruleRepository.GetByCustomerIdAsync(customerId);
        return rules.Select(MapToDto).ToList();
    }

    public async Task<List<BillGroupDto>> GetMyBillsAsync()
    {
        var customerId = _guard.RequireCustomerId();
        var rules = await _ruleRepository.GetByCustomerIdAsync(customerId);
        var primary = await _walletRepository.GetMainCurrencyAsync(customerId);
        var bills = rules.Where(r => r.IsBill).Select(MapToDto).OrderBy(b => b.NextRunDate).ToList();

        string KeyOf(RecurringRuleDto bill) => bill switch
        {
            { IsActive: false } => "finished",
            { DaysUntilNextRun: < 0 } => "overdue",
            { DaysUntilNextRun: <= BillSoonDays } => "soon",
            _ => "later"
        };

        var groups = bills.ToLookup(KeyOf);

        return new[] { "overdue", "soon", "later", "finished" }
            .Where(groups.Contains)
            .Select(key => new BillGroupDto
            {
                Key = key,
                Bills = groups[key].ToList(),
                Totals = groups[key]
                    .Where(b => b.IsActive)
                    .GroupBy(b => b.WalletCurrency ?? string.Empty)
                    .Select(g => new BillTotalDto { Currency = g.Key, Amount = g.Sum(b => b.Amount) })
                    .OrderByDescending(t => t.Currency == primary)
                    .ThenBy(t => t.Currency)
                    .ToList()
            })
            .ToList();
    }

    public async Task<RecurringRuleDto?> GetByIdAsync(Guid id)
    {
        var rule = await _ruleRepository.GetByIdAsync(id);
        if (rule == null) return null;

        _guard.EnsureCustomer(rule.CustomerId);
        return MapToDto(rule);
    }

    public async Task<RecurringRuleDto> CreateAsync(Guid customerId, CreateRecurringRuleRequest request)
    {
        _guard.EnsureCustomer(customerId);

        if (request.Id is { } id && await _ruleRepository.GetByIdAsync(id) is { } existing)
        {
            _guard.EnsureCustomer(existing.CustomerId);
            return MapToDto(existing);
        }

        if (!Enum.IsDefined(typeof(TransactionType), request.TransactionType))
            throw new ArgumentException(Lang.Pick(
                $"Loại giao dịch không hợp lệ: {request.TransactionType}.",
                $"Invalid transaction type: {request.TransactionType}."));

        var type = (TransactionType)request.TransactionType;
        if (!type.IsUserSelectable())
            throw new ArgumentException(Lang.Pick(
                "Giao dịch định kỳ không tạo được lệnh chuyển tiền.",
                "Recurring transactions can't be transfers."));

        if (request.IsBill && type != TransactionType.Expense)
            throw new ArgumentException(Lang.Pick("Hoá đơn chỉ dùng cho khoản chi.", "Bills can only be expenses."));

        if (request.Amount <= 0)
            throw new ArgumentException(Lang.Pick("Số tiền phải lớn hơn 0.", "Amount must be greater than 0."));

        if (!Enum.IsDefined(typeof(RecurrenceFrequency), request.Frequency))
            throw new ArgumentException(Lang.Pick(
                $"Chu kỳ lặp không hợp lệ: {request.Frequency}.",
                $"Invalid frequency: {request.Frequency}."));

        var frequency = (RecurrenceFrequency)request.Frequency;

        if (request.DayOfMonth is { } day && day is < 1 or > 31)
            throw new ArgumentException(Lang.Pick(
                "Ngày trong tháng phải nằm trong khoảng 1-31.",
                "Day of the month must be between 1 and 31."));

        // Chu kỳ theo tháng luôn cần mốc ngày; không truyền thì lấy theo ngày bắt đầu.
        int? dayOfMonth = frequency.IsMonthBased()
            ? request.DayOfMonth ?? _guard.Zone.Today(request.StartDate).Day
            : null;

        // Ví là bắt buộc: giao dịch sinh ra phải rơi vào một ví cụ thể. Không chỉ định thì
        // dùng ví mặc định, và người dùng chưa có ví mặc định thì phải báo lỗi ngay lúc
        // tạo quy tắc, thay vì để job chạy nền hỏng về sau.
        var walletId = request.WalletId
            ?? (await _walletRepository.GetDefaultAsync(customerId))?.Id
            ?? throw new InvalidOperationException(
                Lang.Pick(
                    "Chưa có ví mặc định. Hãy chọn ví cho giao dịch định kỳ.",
                    "There's no default wallet. Please choose a wallet for this recurring transaction."));

        await _guard.EnsureWalletAsync(walletId);
        await EnsureCategoryMatchesAsync(request.CategoryId, type, customerId);

        var rule = new RecurringRule
        {
            Id = request.Id ?? Guid.NewGuid(),
            CustomerId = customerId,
            CategoryId = request.CategoryId,
            WalletId = walletId,
            Description = request.Description,
            Amount = request.Amount,
            TransactionType = type,
            Frequency = frequency,
            DayOfMonth = dayOfMonth,
            NextRunDate = request.StartDate,
            EndDate = request.EndDate,
            IsBill = request.IsBill,
            IsActive = true
        };

        await _ruleRepository.AddAsync(rule);
        return MapToDto(rule);
    }

    public async Task<RecurringRuleDto> UpdateAsync(Guid id, UpdateRecurringRuleRequest request)
    {
        var rule = await _ruleRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy giao dịch định kỳ.", "Recurring transaction not found."));

        _guard.EnsureCustomer(rule.CustomerId);

        if (request.Description != null)
            rule.Description = request.Description;
        if (request.Amount is { } amount)
        {
            if (amount <= 0) throw new ArgumentException(Lang.Pick("Số tiền phải lớn hơn 0.", "Amount must be greater than 0."));
            rule.Amount = amount;
        }
        if (request.Frequency.HasValue)
        {
            if (!Enum.IsDefined(typeof(RecurrenceFrequency), request.Frequency.Value))
                throw new ArgumentException(Lang.Pick(
                    $"Chu kỳ lặp không hợp lệ: {request.Frequency.Value}.",
                    $"Invalid frequency: {request.Frequency.Value}."));

            rule.Frequency = (RecurrenceFrequency)request.Frequency.Value;
        }
        if (request.DayOfMonth.HasValue)
        {
            if (request.DayOfMonth.Value is < 1 or > 31)
                throw new ArgumentException(Lang.Pick(
                    "Ngày trong tháng phải nằm trong khoảng 1-31.",
                    "Day of the month must be between 1 and 31."));

            rule.DayOfMonth = request.DayOfMonth.Value;
            rule.AlignBillToDayOfMonth(_guard.Zone);
        }
        if (request.IsActive.HasValue)
            rule.IsActive = request.IsActive.Value;
        if (request.SkipDueDate is { } skipped)
            rule.CompleteOccurrence(skipped, _guard.Zone);

        await _ruleRepository.UpdateAsync(rule);
        return MapToDto(rule);
    }

    public async Task DeleteAsync(Guid id)
    {
        var rule = await _ruleRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy giao dịch định kỳ.", "Recurring transaction not found."));

        _guard.EnsureCustomer(rule.CustomerId);
        await _ruleRepository.DeleteAsync(id);
    }

    /// <summary>
    /// Danh mục phải cùng loại với quy tắc (không gán "Lương" cho một khoản chi định kỳ)
    /// và phải là danh mục hệ thống hoặc của chính người dùng. Giao dịch thường đã kiểm
    /// điều này; quy tắc định kỳ ghi thẳng qua repository nên phải kiểm ở đây, nếu không
    /// job nền sẽ sinh ra dữ liệu sai mà không ai chặn.
    /// </summary>
    private async Task EnsureCategoryMatchesAsync(
        Guid categoryId, TransactionType type, Guid customerId)
    {
        var category = await _categoryRepository.GetByIdAsync(categoryId)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy danh mục.", "Category not found."));

        if (category.TransactionType != type)
            throw new ArgumentException(
                Lang.Pick(
                    $"Danh mục '{category.Name}' dùng cho {category.TransactionType.DisplayName()}, không dùng được cho {type.DisplayName()}.",
                    $"The category '{Lang.Name(category.Name)}' is for {category.TransactionType.DisplayName()} and can't be used for {type.DisplayName()}."));

        if (category.CustomerId.HasValue && category.CustomerId != customerId)
            throw new KeyNotFoundException(Lang.Pick("Không tìm thấy danh mục.", "Category not found."));
    }

    /// <summary>Chạy tay qua endpoint admin — chỉ để vận hành, việc chạy đều đặn thật sự là
    /// do <see cref="ProcessDueRulesInternalAsync"/> chạy trong job nền.</summary>
    public async Task<List<TransactionDto>> ProcessDueRulesAsync()
    {
        _guard.EnsureAdmin();
        return await ProcessDueRulesInternalAsync();
    }

    /// <summary>
    /// Sinh giao dịch cho mọi quy tắc đã đến hạn, của mọi khách hàng. Job nền
    /// (<c>PushNotificationSchedulerService</c>) gọi mỗi phút; xem <see cref="ProcessDueRulesAsync"/>
    /// cho đường gọi tay qua admin.
    ///
    /// An toàn khi chạy trùng: mỗi (quy tắc, mốc thời gian) chỉ sinh được một giao dịch,
    /// nhờ unique index trên Transactions(RecurringRuleId, TransactionDate). Job chạy lại
    /// sau khi lỗi giữa chừng sẽ bỏ qua phần đã sinh thay vì nhân đôi tiền.
    /// </summary>
    public async Task<List<TransactionDto>> ProcessDueRulesInternalAsync()
    {
        var now = DateTime.UtcNow;
        var dueRules = await _ruleRepository.GetActiveRulesDueAsync(now);
        var generated = new List<TransactionDto>();

        foreach (var rule in dueRules)
        {
            // Job có thể đã ngừng chạy vài kỳ (server tắt, deploy hỏng); bắt kịp từng kỳ một
            // thay vì nhảy thẳng tới hiện tại và bỏ mất các giao dịch ở giữa.
            var safety = 0;
            var zone = DayZone.Of(rule.Customer?.TimeZone);

            while (rule.IsActive && rule.NextRunDate <= now && safety++ < MaxCatchUpOccurrences)
            {
                if (rule.EndDate.HasValue && rule.NextRunDate > rule.EndDate.Value)
                {
                    rule.IsActive = false;
                    break;
                }

                var occurrence = rule.NextRunDate;

                var existing = await _transactionRepository.GetByRecurringRuleOccurrenceAsync(rule.Id, occurrence);
                if (existing == null)
                {
                    var transaction = new Transaction
                    {
                        WalletId = rule.WalletId,
                        CategoryId = rule.CategoryId,
                        Description = rule.Description,
                        Amount = rule.Amount,
                        TransactionType = rule.TransactionType,
                        TransactionDate = occurrence,
                        RecurringRuleId = rule.Id
                    };

                    await _transactionRepository.AddAsync(transaction);
                    _walletActivity.Enqueue(
                        WalletActivity.Of(transaction, rule.CustomerId, WalletActivityKind.Created));
                    generated.Add(MapGeneratedToDto(transaction, rule));
                }

                rule.LastRunDate = occurrence;
                rule.NextRunDate = rule.CalculateNextRunDate(occurrence, zone);

                if (rule.EndDate.HasValue && rule.NextRunDate > rule.EndDate.Value)
                    rule.IsActive = false;
            }

            await _ruleRepository.UpdateAsync(rule);
        }

        return generated;
    }

    private static TransactionDto MapGeneratedToDto(
        Transaction transaction, RecurringRule rule)
    {
        return new TransactionDto
        {
            Id = transaction.Id,
            WalletId = transaction.WalletId,
            WalletName = rule.Wallet?.Name,
            CategoryId = transaction.CategoryId,
            CategoryName = rule.Category?.Name,
            Description = transaction.Description,
            Amount = transaction.Amount,
            TransactionType = (int)transaction.TransactionType,
            TransactionTypeName = transaction.TransactionType.DisplayName(),
            TransactionDate = transaction.TransactionDate,
            IsRecurring = true,
            CreatedAt = transaction.CreatedAt
        };
    }

    private RecurringRuleDto MapToDto(RecurringRule rule)
    {
        return new RecurringRuleDto
        {
            Id = rule.Id,
            CustomerId = rule.CustomerId,
            CategoryId = rule.CategoryId,
            CategoryName = rule.Category?.Name,
            WalletId = rule.WalletId,
            WalletName = rule.Wallet?.Name,
            WalletCurrency = rule.Wallet?.Currency,
            Description = rule.Description,
            Amount = rule.Amount,
            TransactionType = (int)rule.TransactionType,
            TransactionTypeName = rule.TransactionType.DisplayName(),
            Frequency = (int)rule.Frequency,
            FrequencyName = rule.Frequency.DisplayName(),
            NextRunDate = rule.NextRunDate,
            DaysUntilNextRun = _guard.Zone.Today(rule.NextRunDate).DayNumber - _guard.Zone.Today(DateTime.UtcNow).DayNumber,
            LastRunDate = rule.LastRunDate,
            EndDate = rule.EndDate,
            IsActive = rule.IsActive,
            IsBill = rule.IsBill,
            DayOfMonth = rule.DayOfMonth,
            CreatedAt = rule.CreatedAt
        };
    }
}
