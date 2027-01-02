using DDD.Categories;
using DDD.Common;
using DDD.Customers;
using DDD.Events;
using DDD.Exceptions;
using DDD.Localization;
using DDD.Notifications;
using DDD.RecurringRules;
using DDD.Wallets;
using DDD.WalletShares;

namespace DDD.Transactions;

public partial class TransactionService : ITransactionService
{
    private const int TopSpendingCount = 5;
    private const int RecentTransactionCount = 10;
    private const string DefaultCurrency = "VND";

    private readonly ITransactionRepository _transactionRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly ICategoryRepository _categoryRepository;
    private readonly IWalletShareRepository _shareRepository;
    private readonly ICustomerRepository _customerRepository;
    private readonly IEventRepository _eventRepository;
    private readonly IRecurringRuleRepository _ruleRepository;
    private readonly WalletActivityQueue _walletActivity;
    private readonly ResourceGuard _guard;

    public TransactionService(
        ITransactionRepository transactionRepository,
        IWalletRepository walletRepository,
        ICategoryRepository categoryRepository,
        IWalletShareRepository shareRepository,
        ICustomerRepository customerRepository,
        IEventRepository eventRepository,
        IRecurringRuleRepository ruleRepository,
        WalletActivityQueue walletActivity,
        ResourceGuard guard)
    {
        _transactionRepository = transactionRepository;
        _walletRepository = walletRepository;
        _categoryRepository = categoryRepository;
        _shareRepository = shareRepository;
        _customerRepository = customerRepository;
        _eventRepository = eventRepository;
        _ruleRepository = ruleRepository;
        _walletActivity = walletActivity;
        _guard = guard;
    }

    public async Task<PagedResult<TransactionDto>> GetByWalletIdAsync(Guid walletId, int page = 1, int pageSize = 50)
    {
        await _guard.RequireViewableWalletAsync(walletId);

        var (items, total) = await _transactionRepository.GetByWalletIdAsync(walletId, page, pageSize);
        return new PagedResult<TransactionDto>(await MapAsync(items.ToList()), page, pageSize, total);
    }

    public async Task<PagedResult<TransactionDto>> GetByDateRangeAsync(
        Guid walletId, DateTime startDate, DateTime endDate, int page = 1, int pageSize = 50)
    {
        await _guard.RequireViewableWalletAsync(walletId);

        if (endDate < startDate)
            throw new ArgumentException(Lang.Pick(
                "endDate phải lớn hơn hoặc bằng startDate.",
                "endDate can't be before startDate."));

        var (items, total) = await _transactionRepository.GetByDateRangeAsync(
            walletId, startDate, endDate, page, pageSize);

        return new PagedResult<TransactionDto>(await MapAsync(items.ToList()), page, pageSize, total);
    }

    public async Task<PagedResult<TransactionDto>> GetMineAsync(
        Guid? walletId, DateTime? startDate, DateTime? endDate, int page = 1, int pageSize = 50)
    {
        var customerId = await ResolveScopeAsync(walletId);

        if (startDate.HasValue && endDate.HasValue && endDate < startDate)
            throw new ArgumentException(Lang.Pick(
                "endDate phải lớn hơn hoặc bằng startDate.",
                "endDate can't be before startDate."));

        var (items, total) = await _transactionRepository.GetByCustomerAsync(
            customerId, walletId, startDate, endDate, page, pageSize);

        return new PagedResult<TransactionDto>(await MapAsync(items.ToList()), page, pageSize, total);
    }

    public async Task<TransactionTotalsDto> GetTotalsAsync(
        Guid? walletId, DateTime? startDate, DateTime? endDate)
    {
        var customerId = await ResolveScopeAsync(walletId);

        var currency = await ResolveCurrencyAsync(customerId, walletId);

        var totals = await _transactionRepository
            .GetTotalsAsync(customerId, walletId, startDate, endDate, currency);

        return new TransactionTotalsDto
        {
            Currency = currency,
            TotalIncome = totals.Income,
            TotalExpense = totals.Expense,
            NetAmount = totals.Income - totals.Expense,
            TotalTransferIn = totals.TransferIn,
            TotalTransferOut = totals.TransferOut,
            TotalAdjustmentIncrease = totals.AdjustmentIncrease,
            TotalAdjustmentDecrease = totals.AdjustmentDecrease,
            TotalExcludedIncome = totals.ExcludedIncome,
            TotalExcludedExpense = totals.ExcludedExpense,
            TransactionCount = totals.Count
        };
    }

    /// <summary>
    /// Chủ của phạm vi đang xem. Xem gộp thì là chính mình, nên ví người khác chia sẻ không
    /// lọt vào tổng thu chi của mình; xem riêng một ví dùng chung thì là chủ của ví đó.
    /// </summary>
    private async Task<Guid> ResolveScopeAsync(Guid? walletId)
    {
        var viewerId = _guard.RequireCustomerId();

        return walletId.HasValue
            ? (await _guard.RequireViewableWalletAsync(walletId.Value)).CustomerId
            : viewerId;
    }

    /// <summary>
    /// Loại tiền của phạm vi đang xem: lọc theo ví thì lấy tiền của ví đó, xem gộp thì
    /// lấy theo ví mặc định.
    /// </summary>
    private async Task<string> ResolveCurrencyAsync(Guid customerId, Guid? walletId)
    {
        if (walletId.HasValue)
            return (await _walletRepository.GetByIdAsync(walletId.Value))?.Currency ?? DefaultCurrency;

        return await _walletRepository.GetMainCurrencyAsync(customerId) ?? DefaultCurrency;
    }

    public async Task<TransactionOverviewDto> GetOverviewAsync(
        int? month = null, int? year = null, Guid? walletId = null, int monthStartDay = 1)
    {
        var customerId = await ResolveScopeAsync(walletId);

        if (month is < 1 or > 12)
            throw new ArgumentException(Lang.Pick("Tháng phải nằm trong khoảng 1-12.", "Month must be between 1 and 12."));

        if (year is < 2000 or > 2100)
            throw new ArgumentException(Lang.Pick("Năm phải nằm trong khoảng 2000-2100.", "Year must be between 2000 and 2100."));

        var today = _guard.Zone.Today(DateTime.UtcNow);
        var current = FinancialMonth.Of(today, monthStartDay);
        var period = new FinancialMonth(year ?? current.Year, month ?? current.Month, monthStartDay);

        // Số liệu chỉ có nghĩa trong một loại tiền.
        var currency = await ResolveCurrencyAsync(customerId, walletId);

        var (income, expense) = await _transactionRepository
            .GetMonthlyTotalsAsync(customerId, period, _guard.Zone, currency, walletId);

        var topSpending = await _transactionRepository
            .GetTopSpendingAsync(customerId, period, _guard.Zone, currency, TopSpendingCount, walletId);

        var recent = await _transactionRepository
            .GetRecentByCustomerAsync(customerId, RecentTransactionCount, walletId);

        var (_, previousExpense) = await _transactionRepository
            .GetMonthlyTotalsAsync(customerId, period.Previous, _guard.Zone, currency, walletId);

        return new TransactionOverviewDto
        {
            Month = period.Month,
            Year = period.Year,
            Currency = currency,
            TotalIncome = income,
            TotalExpense = expense,
            NetAmount = income - expense,
            PreviousMonthExpense = previousExpense,
            AverageDailyExpense = expense == 0 ? 0 : Math.Round(expense / ElapsedDays(period, today), 2),
            TopSpending = topSpending
                .Select(row => new CategorySpendingDto
                {
                    CategoryId = row.CategoryId,
                    CategoryName = row.CategoryName,
                    CategoryIcon = row.Icon,
                    CategoryColor = row.Color,
                    Amount = row.Amount,
                    // Chia cho 0 khi tháng chưa có khoản chi nào.
                    Percent = expense == 0 ? 0 : Math.Round(row.Amount / expense * 100, 2)
                })
                .ToList(),
            RecentTransactions = await MapAsync(recent.ToList())
        };
    }

    /// <summary>
    /// Số ngày dùng để chia trung bình: tháng hiện tại thì đếm tới hôm nay, tháng khác
    /// thì lấy trọn số ngày của tháng đó.
    /// </summary>
    private static int ElapsedDays(FinancialMonth month, DateOnly today)
    {
        var end = today >= month.First && today < month.Next ? today.AddDays(1) : month.Next;
        return end.DayNumber - month.First.DayNumber;
    }

    public async Task<TransactionDto?> GetByIdAsync(Guid id)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id);
        if (transaction == null) return null;

        await _guard.RequireViewableWalletAsync(transaction.WalletId);
        return await MapAsync(transaction);
    }

    public async Task<TransactionDto> CreateAsync(CreateTransactionRequest request)
    {
        var wallet = await _guard.RequireWritableWalletAsync(request.WalletId);

        // Client gửi lại một thao tác đã gửi thành công (mạng chập chờn, app bị kill
        // trước khi nhận response) thì trả lại đúng bản ghi cũ, không tạo bản thứ hai.
        if (request.Id.HasValue)
        {
            var existing = await _transactionRepository.GetByIdAsync(request.Id.Value);
            if (existing != null)
            {
                await _guard.RequireViewableWalletAsync(existing.WalletId);
                return await MapAsync(existing);
            }
        }

        var transaction = BuildNew(request, wallet);
        if (transaction.CategoryId is { } categoryId)
            await EnsureCategoryMatchesAsync(categoryId, transaction.TransactionType, wallet.Id);

        await ApplyEventAsync(transaction, request.EventId);
        await CompleteBillAsync(request);

        await _transactionRepository.AddAsync(transaction);
        QueueNotice(transaction, WalletActivityKind.Created);
        return await MapAsync(transaction);
    }

    /// <summary>Kiểm những gì không cần hỏi database rồi dựng bản ghi; danh mục và sự kiện thì chỗ gọi tự kiểm.</summary>
    private Transaction BuildNew(CreateTransactionRequest request, Wallet wallet)
    {
        var type = ParseUserType(request.TransactionType);
        EnsureMayAdjust(type, wallet);
        EnsureAmountPositive(request.Amount);
        EnsureTextFits(request.Description, request.Note);
        EnsureHasTimeZone(request.TransactionDate, Lang.Pick("Ngày giao dịch", "Transaction date"));

        // Điều chỉnh số dư không thuộc danh mục nào, giống hai vế chuyển ví — ngược lại,
        // giao dịch thường luôn phải có danh mục.
        if (type.IsAdjustment() && request.CategoryId.HasValue)
            throw new ArgumentException(Lang.Pick(
                "Giao dịch điều chỉnh số dư không được gán danh mục.",
                "Balance adjustments can't have a category."));
        if (!type.IsAdjustment() && !request.CategoryId.HasValue)
            throw new ArgumentException(Lang.Pick("Phải chọn danh mục.", "Please choose a category."));

        var transaction = new Transaction
        {
            Id = request.Id ?? Guid.NewGuid(),
            WalletId = request.WalletId,
            CategoryId = request.CategoryId,
            Description = request.Description,
            Amount = request.Amount,
            TransactionType = type,
            TransactionDate = request.TransactionDate,
            Note = request.Note,
            ExcludeFromReport = request.ExcludeFromReport,
            CreatedByCustomerId = _guard.ViewerId
        };
        ApplyDebtInfo(transaction, request.Counterparty, request.DueDate);
        return transaction;
    }

    /// <summary>
    /// Chỉ đổi hoá đơn trong bộ nhớ: lần lưu giao dịch ngay sau đó ghi cả hai trong một transaction, nên
    /// không có lúc nào hoá đơn đã trả mà khoản chi thì chưa có.
    /// </summary>
    private async Task CompleteBillAsync(CreateTransactionRequest request)
    {
        if (request.BillId is not { } billId || request.BillDueDate is not { } dueDate) return;

        var bill = await _ruleRepository.GetByIdAsync(billId);
        if (bill != null && bill.CustomerId == _guard.ViewerId) bill.CompleteOccurrence(dueDate, _guard.Zone);
    }

    public async Task<TransferDto> CreateTransferAsync(CreateTransferRequest request)
    {
        if (request.FromWalletId == request.ToWalletId)
            throw new ArgumentException(Lang.Pick("Ví nguồn và ví đích phải khác nhau.", "The two wallets must be different."));

        await _guard.EnsureWalletAsync(request.FromWalletId);
        await _guard.EnsureWalletAsync(request.ToWalletId);

        if (request.OutgoingId.HasValue != request.IncomingId.HasValue
            || (request.OutgoingId.HasValue && request.OutgoingId == request.IncomingId))
            throw new ArgumentException(Lang.Pick(
                "Hai vế chuyển tiền phải có hai mã khác nhau.",
                "The two sides of a transfer must have different ids."));

        if (await FindSentTransferAsync(request) is { } sent) return sent;

        EnsureAmountPositive(request.Amount);
        EnsureTextFits(request.Description, request.Note);
        EnsureHasTimeZone(request.TransactionDate, Lang.Pick("Ngày giao dịch", "Transaction date"));

        var receivedAmount = request.ReceivedAmount ?? request.Amount;
        EnsureAmountPositive(receivedAmount);

        var from = await _walletRepository.GetByIdAsync(request.FromWalletId)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ví.", "Wallet not found."));
        var to = await _walletRepository.GetByIdAsync(request.ToWalletId)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ví.", "Wallet not found."));

        // Hai ví khác loại tiền thì số tiền nhận không thể suy ra được, phải do client quy đổi.
        if (from.Currency != to.Currency && !request.ReceivedAmount.HasValue)
            throw new ArgumentException(
                Lang.Pick(
                    $"Hai ví khác loại tiền ({from.Currency} và {to.Currency}), phải truyền receivedAmount đã quy đổi.",
                    $"The wallets use different currencies ({from.Currency} and {to.Currency}), so a converted receivedAmount is required."));

        // App cũng lấy id vế đi làm mã nhóm, nên cặp ghi lúc mất mạng khớp sẵn với bản ở đây.
        var groupId = request.OutgoingId ?? Guid.NewGuid();

        // Mỗi vế mang nhãn theo chiều tiền, không nhét tên hai ví vào đây: ví bên kia đã
        // nằm ở CounterWalletName, và client hiện nó ở dòng phụ. Ghép cả hai tên vào
        // description làm dòng tiêu đề dài ra rồi lặp lại đúng thứ ngay bên dưới.
        var outgoingDescription = string.IsNullOrWhiteSpace(request.Description)
            ? Lang.Pick("Chuyển tiền", "Transfer out")
            : request.Description;
        var incomingDescription = string.IsNullOrWhiteSpace(request.Description)
            ? Lang.Pick("Nhận tiền", "Transfer in")
            : request.Description;

        var outgoing = new Transaction
        {
            Id = request.OutgoingId ?? Guid.NewGuid(),
            WalletId = from.Id,
            CounterWalletId = to.Id,
            TransferGroupId = groupId,
            TransactionType = TransactionType.TransferOut,
            Amount = request.Amount,
            Description = outgoingDescription,
            Note = request.Note,
            TransactionDate = request.TransactionDate
        };

        var incoming = new Transaction
        {
            Id = request.IncomingId ?? Guid.NewGuid(),
            WalletId = to.Id,
            CounterWalletId = from.Id,
            TransferGroupId = groupId,
            TransactionType = TransactionType.TransferIn,
            Amount = receivedAmount,
            Description = incomingDescription,
            Note = request.Note,
            TransactionDate = request.TransactionDate
        };

        await _transactionRepository.AddTransferAsync(outgoing, incoming);
        QueueNotice(outgoing, WalletActivityKind.Created);
        QueueNotice(incoming, WalletActivityKind.Created);

        outgoing.Wallet = from;
        outgoing.CounterWallet = to;
        incoming.Wallet = to;
        incoming.CounterWallet = from;

        return new TransferDto
        {
            TransferGroupId = groupId,
            Outgoing = await MapAsync(outgoing),
            Incoming = await MapAsync(incoming)
        };
    }

    private async Task<TransferDto?> FindSentTransferAsync(CreateTransferRequest request)
    {
        if (request.OutgoingId is not { } outgoingId || request.IncomingId is not { } incomingId) return null;

        var outgoing = await _transactionRepository.GetByIdAsync(outgoingId);
        var incoming = await _transactionRepository.GetByIdAsync(incomingId);
        if (outgoing is null && incoming is null) return null;

        if (outgoing?.TransferGroupId is not { } groupId || incoming?.TransferGroupId != groupId)
            throw new ArgumentException(Lang.Pick(
                "Mã giao dịch chuyển tiền đã được dùng.",
                "This transfer id has already been used."));

        await _guard.EnsureWalletAsync(outgoing.WalletId);
        await _guard.EnsureWalletAsync(incoming.WalletId);

        return new TransferDto
        {
            TransferGroupId = groupId,
            Outgoing = await MapAsync(outgoing),
            Incoming = await MapAsync(incoming)
        };
    }

    public async Task<TransactionDto> UpdateAsync(Guid id, UpdateTransactionRequest request)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy giao dịch.", "Transaction not found."));

        var wallet = await _guard.RequireEditableTransactionAsync(transaction);

        // Sửa lẻ một vế chuyển tiền sẽ làm hai vế lệch nhau. Muốn đổi thì xoá rồi tạo lại.
        if (transaction.TransferGroupId.HasValue)
            throw new InvalidOperationException(
                Lang.Pick(
                    "Không sửa được một vế của giao dịch chuyển tiền. Hãy xoá và tạo lại.",
                    "One side of a transfer can't be edited. Please delete it and create it again."));

        // Chụp lại trước khi sửa: người ở ví cũ phải thấy khoản của họ mất đi, không phải khoản mới.
        var before = _guard.ViewerId is { } editorId
            ? WalletActivity.Of(transaction, editorId, WalletActivityKind.Deleted, _guard.ViewerDeviceId)
            : null;

        if (request.WalletId.HasValue && request.WalletId.Value != wallet.Id)
            await MoveToWalletAsync(transaction, wallet, request.WalletId.Value);

        if (request.TransactionType.HasValue)
            transaction.TransactionType = ParseUserType(request.TransactionType.Value);

        EnsureMayAdjust(transaction.TransactionType, wallet);

        if (request.CategoryId.HasValue)
            transaction.CategoryId = request.CategoryId.Value;

        if (transaction.CategoryId.HasValue)
            await EnsureCategoryMatchesAsync(
                transaction.CategoryId.Value, transaction.TransactionType, transaction.WalletId);

        EnsureTextFits(request.Description, request.Note);
        if (request.TransactionDate.HasValue)
            EnsureHasTimeZone(request.TransactionDate.Value, Lang.Pick("Ngày giao dịch", "Transaction date"));

        if (request.Description != null) transaction.Description = request.Description;
        if (request.Amount.HasValue)
        {
            EnsureAmountPositive(request.Amount.Value);
            transaction.Amount = request.Amount.Value;
        }
        if (request.TransactionDate.HasValue) transaction.TransactionDate = request.TransactionDate.Value;
        if (request.Note != null) transaction.Note = request.Note;
        ApplyDebtInfo(transaction, request.Counterparty, request.DueDate);
        if (request.ExcludeFromReport is { } exclude) transaction.ExcludeFromReport = exclude;
        await ApplyEventAsync(transaction, request.EventId);

        transaction.UpdatedAt = DateTime.UtcNow;

        await _transactionRepository.UpdateAsync(transaction);

        var moved = transaction.WalletId != wallet.Id;
        if (moved && before != null) _walletActivity.Enqueue(before);
        QueueNotice(transaction, moved ? WalletActivityKind.Created : WalletActivityKind.Updated);

        return await MapAsync(transaction);
    }

    private async Task MoveToWalletAsync(Transaction transaction, Wallet from, Guid toWalletId)
    {
        var to = await _guard.RequireWritableWalletAsync(toWalletId);

        // Danh mục riêng, người ghi và lượt đồng bộ của hai chủ ví đều khác nhau.
        if (to.CustomerId != from.CustomerId)
            throw new ArgumentException(
                Lang.Pick(
                    "Không chuyển được giao dịch sang ví của người khác. Hãy xoá rồi ghi lại ở ví kia.",
                    "You can't move a transaction to someone else's wallet. Delete it and record it there instead."));

        if (await _shareRepository.HasMembersAsync(from.Id))
            transaction.MovedFromWalletId = from.Id;

        transaction.WalletId = to.Id;
    }

    public async Task DeleteAsync(Guid id)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy giao dịch.", "Transaction not found."));

        await _guard.RequireEditableTransactionAsync(transaction);

        // Với giao dịch chuyển tiền, repository xoá luôn vế đối ứng. Vế kia nằm ở ví khác
        // nhưng cùng chủ, và quyền sở hữu đã được kiểm ở trên qua ví này: chỉ chủ ví tạo
        // được giao dịch chuyển tiền, nên người được chia sẻ không bao giờ xoá được vế nào.
        await _transactionRepository.DeleteAsync(id);
        QueueNotice(transaction, WalletActivityKind.Deleted);

        if (transaction is { TransferGroupId: not null, CounterWalletId: { } counterWalletId }
            && _guard.ViewerId is { } viewerId)
        {
            _walletActivity.Enqueue(WalletActivity.Of(
                transaction, viewerId, WalletActivityKind.Deleted, _guard.ViewerDeviceId) with
            {
                WalletId = counterWalletId,
                // Hai ví khác loại tiền thì số tiền vế kia khác, mà ở đây chỉ cầm vế này.
                SignedAmount = null
            });
        }
    }

    /// <summary>Admin sửa hộ thì không báo: không có tên khách hàng nào để nói là ai làm.</summary>
    private void QueueNotice(Transaction transaction, WalletActivityKind kind)
    {
        if (_guard.ViewerId is { } actorId)
            _walletActivity.Enqueue(WalletActivity.Of(transaction, actorId, kind, _guard.ViewerDeviceId));
    }

    /// <summary>
    /// Chấp nhận Income/Expense/Debt/DebtOut (giao dịch thường, có danh mục) và
    /// AdjustmentIncrease/AdjustmentDecrease (điều chỉnh số dư, không danh mục).
    /// Chuyển tiền đi qua <see cref="CreateTransferAsync"/> vì nó tạo hai bản ghi liên kết,
    /// không phải một giao dịch đơn lẻ như các loại còn lại.
    /// </summary>
    private static TransactionType ParseUserType(int value)
    {
        if (!Enum.IsDefined(typeof(TransactionType), value))
            throw new ArgumentException(Lang.Pick(
                $"Loại giao dịch không hợp lệ: {value}.",
                $"Invalid transaction type: {value}."));

        var type = (TransactionType)value;

        if (!type.IsUserSelectable() && !type.IsAdjustment())
            throw new ArgumentException(Lang.Pick(
                "Giao dịch chuyển tiền phải tạo qua endpoint chuyển tiền.",
                "Transfers must be created through the transfer endpoint."));

        return type;
    }

    /// <summary>Điều chỉnh là đặt lại số dư của ví, việc của chủ ví chứ không phải một khoản thu chi.</summary>
    private void EnsureMayAdjust(TransactionType type, Wallet wallet)
    {
        if (type.IsAdjustment() && !_guard.Owns(wallet))
            throw new ForbiddenAccessException(Lang.Pick(
                "Chỉ chủ ví mới điều chỉnh được số dư.",
                "Only the wallet owner can adjust the balance."));
    }

    private static string? ParseCounterparty(string? counterparty)
    {
        var name = counterparty?.Trim() ?? string.Empty;
        if (name.Length > MaxCounterpartyLength)
            throw new ArgumentException(Lang.Pick(
                $"Tên người vay/cho vay không được dài quá {MaxCounterpartyLength} ký tự.",
                $"The lender/borrower name can't be longer than {MaxCounterpartyLength} characters."));

        return name.Length == 0 ? null : name;
    }

    /// <summary>
    /// Đổi một khoản cho vay thành khoản chi thì tên và hạn trả phải mất theo. Bỏ qua chứ không
    /// báo lỗi: app ghi trước gửi sau, báo lỗi ở đây là hàng đợi của họ kẹt lại.
    /// </summary>
    private static void ApplyDebtInfo(Transaction transaction, string? counterparty, DateTime? dueDate)
    {
        if (!transaction.TransactionType.IsDebt())
        {
            transaction.Counterparty = null;
            transaction.DueDate = null;
            return;
        }

        if (counterparty != null) transaction.Counterparty = ParseCounterparty(counterparty);

        if (dueDate is not { } due) return;

        if (due == DateTime.MinValue)
        {
            transaction.DueDate = null;
            return;
        }

        EnsureHasTimeZone(due, Lang.Pick("Hạn trả", "Due date"));
        transaction.DueDate = due;
    }

    /// <summary>
    /// Sự kiện đã xoá ở máy khác, hoặc không dùng được với ví này, thì bỏ qua chứ không báo lỗi —
    /// cùng lý do với <see cref="ApplyDebtInfo"/>. Người được chia sẻ ví chỉ gắn được sự kiện của đúng ví đó:
    /// sự kiện khác của chủ ví thì họ không nhìn thấy.
    /// </summary>
    private async Task ApplyEventAsync(Transaction transaction, Guid? eventId)
    {
        // App gửi lại nguyên bản ghi khi sửa; người dùng chung ví không được làm mất sự kiện riêng của chủ ví.
        if (eventId is not { } id || id == transaction.EventId) return;

        var found = id == Guid.Empty ? null : await _eventRepository.GetByIdAsync(id);
        var wallet = found is null ? null : await _walletRepository.GetByIdAsync(transaction.WalletId);

        var usable = found != null && wallet != null && found.CustomerId == wallet.CustomerId
            && (_guard.Owns(wallet) || found.WalletId == wallet.Id);
        transaction.EventId = usable ? id : null;
    }

    private static void EnsureAmountPositive(decimal amount)
    {
        if (amount <= 0)
            throw new ArgumentException(Lang.Pick("Số tiền phải lớn hơn 0.", "Amount must be greater than 0."));
    }

    /// <summary>
    /// Mốc thời gian phải kèm múi giờ.
    ///
    /// Cột là <c>timestamp with time zone</c> và Npgsql từ chối <c>DateTime</c> có
    /// <c>Kind=Unspecified</c> — để nó xuống tới DB thì lỗi trả về là
    /// "An error occurred while saving the entity changes", không nói được gì cho client.
    /// Server cũng không đoán hộ được: "17:00" không kèm múi giờ là 17:00 ở đâu?
    /// </summary>
    private static void EnsureHasTimeZone(DateTime value, string field)
    {
        if (value.Kind == DateTimeKind.Unspecified)
            throw new ArgumentException(
                Lang.Pick(
                    $"{field} phải kèm múi giờ, ví dụ 2026-08-22T10:00:00Z.",
                    $"{field} must include a time zone, for example 2026-08-22T10:00:00Z."));
    }

    /// <summary>Giới hạn của cột trong DB, xem TransactionConfiguration.</summary>
    private const int MaxDescriptionLength = 255;
    private const int MaxNoteLength = 500;
    private const int MaxCounterpartyLength = 100;

    /// <summary>
    /// Kiểm độ dài trước khi xuống DB. Để Postgres tự chặn thì lỗi về là 22001, và người
    /// dùng nhận một thông điệp chung chung không nói được trường nào quá dài.
    /// </summary>
    private static void EnsureTextFits(string? description, string? note)
    {
        if (description is { Length: > MaxDescriptionLength })
            throw new ArgumentException(
                Lang.Pick(
                    $"Tên giao dịch không được dài quá {MaxDescriptionLength} ký tự.",
                    $"Transaction name can't be longer than {MaxDescriptionLength} characters."));

        if (note is { Length: > MaxNoteLength })
            throw new ArgumentException(
                Lang.Pick(
                    $"Ghi chú không được dài quá {MaxNoteLength} ký tự.",
                    $"Notes can't be longer than {MaxNoteLength} characters."));
    }

    /// <summary>
    /// Danh mục phải cùng loại với giao dịch (không gán "Lương" cho một khoản chi) và phải
    /// là danh mục hệ thống hoặc của chính chủ ví.
    /// </summary>
    private async Task EnsureCategoryMatchesAsync(Guid categoryId, TransactionType type, Guid walletId)
    {
        var category = await _categoryRepository.GetByIdAsync(categoryId)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy danh mục.", "Category not found."));

        if (category.TransactionType != type)
            throw new ArgumentException(
                Lang.Pick(
                    $"Danh mục '{category.Name}' dùng cho {DetailedTypeName(category.TransactionType)}, không dùng được cho {DetailedTypeName(type)}.",
                    $"The category '{Lang.Name(category.Name)}' is for {DetailedTypeName(category.TransactionType)} and can't be used for {DetailedTypeName(type)}."));

        if (category.CustomerId.HasValue)
        {
            var wallet = await _walletRepository.GetByIdAsync(walletId)
                ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ví.", "Wallet not found."));

            if (category.CustomerId != wallet.CustomerId)
                throw new KeyNotFoundException(Lang.Pick("Không tìm thấy danh mục.", "Category not found."));
        }
    }

    /// <summary>
    /// <see cref="Debt"/> và <see cref="DebtOut"/> cùng hiển thị "Vay/Nợ" ở mọi nơi khác (tab,
    /// tên danh mục) — đúng ý muốn gộp chung. Nhưng thông báo lỗi lệch category cần phân biệt
    /// được hai chiều, không thì người dùng đọc "dùng cho Vay/Nợ, không dùng được cho Vay/Nợ"
    /// mà không hiểu vì sao.
    /// </summary>
    private static string DetailedTypeName(TransactionType type) => type switch
    {
        TransactionType.Debt => Lang.Pick("Vay/Nợ (tiền vào)", "Debt (money in)"),
        TransactionType.DebtOut => Lang.Pick("Vay/Nợ (tiền ra)", "Debt (money out)"),
        _ => type.DisplayName()
    };

    private async Task<List<TransactionDto>> MapAsync(IReadOnlyCollection<Transaction> transactions)
    {
        var creatorName = await TransactionCreators.NamesForAsync(
            transactions, _guard.ViewerId, _customerRepository);

        return transactions.Select(t => MapToDto(t, creatorName(t))).ToList();
    }

    private async Task<TransactionDto> MapAsync(Transaction transaction) =>
        (await MapAsync([transaction]))[0];

    private static TransactionDto MapToDto(Transaction t, string? createdByName)
    {
        return new TransactionDto
        {
            Id = t.Id,
            WalletId = t.WalletId,
            WalletName = t.Wallet?.Name,
            CategoryId = t.CategoryId,
            CategoryName = t.Category?.Name,
            CategoryIcon = t.Category?.Icon,
            CategoryColor = t.Category?.Color,
            Description = t.Description,
            Amount = t.Amount,
            TransactionType = (int)t.TransactionType,
            TransactionTypeName = t.TransactionType.DisplayName(),
            TransactionDate = t.TransactionDate,
            Note = t.Note,
            Counterparty = t.Counterparty,
            DueDate = t.DueDate,
            ExcludeFromReport = t.ExcludeFromReport,
            EventId = t.EventId,
            PhotoIds = t.PhotoIds,
            TransferGroupId = t.TransferGroupId,
            CounterWalletId = t.CounterWalletId,
            CounterWalletName = t.CounterWallet?.Name,
            IsTransfer = t.IsTransfer,
            IsAdjustment = t.TransactionType.IsAdjustment(),
            IsRecurring = t.IsRecurring,
            CreatedByName = createdByName,
            CreatedAt = t.CreatedAt
        };
    }
}
