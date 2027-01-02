using DDD.Common;
using DDD.Localization;
using DDD.Subscriptions;
using DDD.Transactions;
using DDD.WalletShares;

namespace DDD.Wallets;

public class WalletService : IWalletService
{
    private readonly IWalletRepository _walletRepository;
    private readonly ITransactionRepository _transactionRepository;
    private readonly IWalletShareRepository _shareRepository;
    private readonly IPlanLimitService _planLimits;
    private readonly ResourceGuard _guard;

    public WalletService(
        IWalletRepository walletRepository,
        ITransactionRepository transactionRepository,
        IWalletShareRepository shareRepository,
        IPlanLimitService planLimits,
        ResourceGuard guard)
    {
        _walletRepository = walletRepository;
        _transactionRepository = transactionRepository;
        _shareRepository = shareRepository;
        _planLimits = planLimits;
        _guard = guard;
    }

    public async Task<List<WalletDto>> GetByCustomerIdAsync(Guid customerId)
    {
        _guard.EnsureCustomer(customerId);

        var wallets = (await _walletRepository.GetByCustomerIdAsync(customerId)).ToList();

        // Admin xem một khách hàng thì chỉ thấy ví của khách đó.
        IReadOnlyList<WalletShare> shares = _guard.IsAdmin
            ? []
            : await _shareRepository.GetAcceptedByCustomerAsync(customerId);

        // Một truy vấn gộp cho mọi ví thay vì mỗi ví một lần đọc.
        var netAmounts = await _transactionRepository.GetNetAmountByWalletIdsAsync(
            wallets.Select(w => w.Id).Concat(shares.Select(s => s.WalletId)), _guard.Zone);

        var recordedByOthers = await _transactionRepository.GetWalletIdsWithOtherRecordersAsync(customerId);

        return wallets
            .Select(w =>
            {
                var dto = MapWalletToDto(w, netAmounts.GetValueOrDefault(w.Id));
                dto.HasOtherRecorders = recordedByOthers.Contains(w.Id);
                return dto;
            })
            .Concat(shares.Select(s =>
                MapSharedWalletToDto(s, s.Wallet!, netAmounts.GetValueOrDefault(s.WalletId))))
            .ToList();
    }

    public async Task<WalletSummaryDto> GetSummaryAsync(Guid customerId)
    {
        _guard.EnsureCustomer(customerId);

        var wallets = (await _walletRepository.GetByCustomerIdAsync(customerId))
            .Where(w => w.IsActive)
            .ToList();

        var netAmounts = await _transactionRepository.GetNetAmountByWalletIdsAsync(wallets.Select(w => w.Id), _guard.Zone);

        var counted = wallets.Where(w => !w.ExcludeFromTotal).ToList();

        return new WalletSummaryDto
        {
            // Gom theo loại tiền thay vì cộng dồn tất cả: 1 triệu VND và 40 USD không
            // cộng được với nhau nếu không có tỷ giá.
            Totals = counted
                .GroupBy(w => w.Currency)
                .Select(g => new CurrencyTotalDto
                {
                    Currency = g.Key,
                    Total = g.Sum(w => w.InitialBalance + netAmounts.GetValueOrDefault(w.Id)),
                    WalletCount = g.Count()
                })
                .OrderByDescending(t => t.WalletCount)
                .ThenBy(t => t.Currency)
                .ToList(),
            ExcludedWalletCount = wallets.Count - counted.Count
        };
    }

    public async Task<WalletDto?> GetByIdAsync(Guid id)
    {
        var wallet = await _walletRepository.GetByIdAsync(id);
        if (wallet == null) return null;

        await _guard.RequireViewableWalletAsync(id);

        var net = await _transactionRepository.GetNetAmountByWalletIdAsync(id, _guard.Zone);
        if (_guard.Owns(wallet)) return MapWalletToDto(wallet, net);

        var share = await _shareRepository.GetAcceptedAsync(id, _guard.RequireCustomerId());
        return share == null ? null : MapSharedWalletToDto(share, wallet, net);
    }

    public async Task<WalletDto> CreateAsync(Guid customerId, CreateWalletRequest request)
    {
        _guard.EnsureCustomer(customerId);

        if (!Enum.IsDefined(typeof(WalletType), request.WalletType))
            throw new ArgumentException(Lang.Pick(
                $"Loại ví không hợp lệ: {request.WalletType}.",
                $"Invalid wallet type: {request.WalletType}."));

        EnsureNoteFits(request.Note);

        if (request.TargetAmount is { } newTarget && newTarget < 0)
            throw new ArgumentException(Lang.Pick("Số tiền mục tiêu phải lớn hơn 0.", "Goal amount must be greater than 0."));

        if (request.TargetDate.HasValue)
            EnsureHasTimeZone(request.TargetDate.Value, Lang.Pick("Ngày kết thúc mục tiêu", "Goal end date"));

        var isCredit = request.WalletType == (int)WalletType.Credit;
        if (isCredit && request.CreditLimit is null)
            throw new ArgumentException(Lang.Pick("Ví tín dụng phải có hạn mức.", "A credit wallet needs a credit limit."));

        EnsureCreditFits(request.CreditLimit, request.StatementDay, request.PaymentDueDay);

        // Gửi lại thao tác đã thành công thì trả lại bản ghi cũ, không tạo ví thứ hai.
        if (request.Id.HasValue)
        {
            var existing = await _walletRepository.GetByIdAsync(request.Id.Value);
            if (existing != null)
            {
                _guard.EnsureCustomer(existing.CustomerId);

                var net = await _transactionRepository.GetNetAmountByWalletIdAsync(existing.Id, _guard.Zone);
                return MapWalletToDto(existing, net);
            }
        }

        // Sau bước nhận lại lệnh gửi trùng: gửi lại ví thứ hai đã tạo xong không phải là tạo ví thứ ba.
        if (!_guard.IsAdmin) await _planLimits.EnsureCanAddWalletAsync(customerId);

        var wallet = new Wallet
        {
            Id = request.Id ?? Guid.NewGuid(),
            CustomerId = customerId,
            Name = request.Name,
            Currency = request.Currency ?? "VND",
            Color = request.Color ?? "#2563EB",
            Icon = request.Icon,
            WalletType = (WalletType)request.WalletType,
            BankName = request.BankName,
            Note = request.Note,
            InitialBalance = request.InitialBalance,
            IsDefault = request.IsDefault,
            ExcludeFromTotal = request.ExcludeFromTotal,
            TargetAmount = request.TargetAmount is > 0 ? request.TargetAmount : null,
            TargetDate = request.TargetDate,
            CreditLimit = isCredit ? request.CreditLimit : null,
            StatementDay = isCredit ? DayOrNull(request.StatementDay) : null,
            PaymentDueDay = isCredit ? DayOrNull(request.PaymentDueDay) : null,
            SortOrder = request.SortOrder,
            HiddenCategoryIds = Distinct(request.HiddenCategoryIds),
            IsActive = request.IsActive ?? true
        };

        await _walletRepository.AddAsync(wallet);

        // Ví mới chưa có giao dịch nên số dư đúng bằng số dư ban đầu.
        return MapWalletToDto(wallet, 0m);
    }

    public async Task<WalletDto> UpdateAsync(Guid id, UpdateWalletRequest request)
    {
        var wallet = await _walletRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ví.", "Wallet not found."));

        _guard.EnsureCustomer(wallet.CustomerId);

        EnsureNoteFits(request.Note);

        if (request.Name != null) wallet.Name = request.Name;
        if (request.Color != null) wallet.Color = request.Color;
        if (request.Icon != null) wallet.Icon = request.Icon;
        if (request.BankName != null) wallet.BankName = request.BankName;
        if (request.Note != null) wallet.Note = request.Note;
        if (request.InitialBalance.HasValue) wallet.InitialBalance = request.InitialBalance.Value;
        if (request.IsDefault.HasValue) wallet.IsDefault = request.IsDefault.Value;
        var archiving = request.IsActive == false && wallet.IsActive;
        if (request.IsActive.HasValue) wallet.IsActive = request.IsActive.Value;
        // Ví mặc định được điền sẵn vào giao dịch mới, mà ví đã lưu trữ thì không ghi thêm nữa.
        if (!wallet.IsActive) wallet.IsDefault = false;
        if (request.ExcludeFromTotal.HasValue) wallet.ExcludeFromTotal = request.ExcludeFromTotal.Value;

        if (request.TargetAmount.HasValue)
        {
            if (request.TargetAmount.Value == 0)
            {
                wallet.TargetAmount = null;
            }
            else
            {
                if (request.TargetAmount.Value < 0)
                    throw new ArgumentException(Lang.Pick(
                        "Số tiền mục tiêu phải lớn hơn 0.",
                        "Goal amount must be greater than 0."));

                wallet.TargetAmount = request.TargetAmount.Value;
            }
        }

        if (request.TargetDate.HasValue)
        {
            if (request.TargetDate.Value == DateTime.MinValue)
            {
                wallet.TargetDate = null;
            }
            else
            {
                EnsureHasTimeZone(request.TargetDate.Value, Lang.Pick("Ngày kết thúc mục tiêu", "Goal end date"));
                wallet.TargetDate = request.TargetDate.Value;
            }
        }

        if (wallet.WalletType == WalletType.Credit)
        {
            EnsureCreditFits(request.CreditLimit, request.StatementDay, request.PaymentDueDay);
            if (request.CreditLimit.HasValue) wallet.CreditLimit = request.CreditLimit;
            if (request.StatementDay.HasValue) wallet.StatementDay = DayOrNull(request.StatementDay);
            if (request.PaymentDueDay.HasValue) wallet.PaymentDueDay = DayOrNull(request.PaymentDueDay);
        }

        if (request.SortOrder.HasValue) wallet.SortOrder = request.SortOrder;
        if (request.HiddenCategoryIds != null) wallet.HiddenCategoryIds = Distinct(request.HiddenCategoryIds);

        wallet.UpdatedAt = DateTime.UtcNow;
        await _walletRepository.UpdateAsync(wallet);
        if (archiving) await _walletRepository.DisableRecurringRulesAsync(id);

        var net = await _transactionRepository.GetNetAmountByWalletIdAsync(id, _guard.Zone);
        return MapWalletToDto(wallet, net);
    }

    public async Task DeleteAsync(Guid id)
    {
        await _guard.EnsureWalletAsync(id);
        await _walletRepository.DeleteAsync(id);
    }

    private const int MaxNoteLength = 500;

    private const int MaxHiddenCategories = 1000;

    private static void EnsureCreditFits(decimal? limit, int? statementDay, int? dueDay)
    {
        if (limit <= 0) throw new ArgumentException(Lang.Pick(
            "Hạn mức tín dụng phải lớn hơn 0.",
            "Credit limit must be greater than 0."));
        if (statementDay is < 0 or > 31) throw new ArgumentException(Lang.Pick(
            "Ngày sao kê phải từ 1 đến 31.",
            "Statement day must be between 1 and 31."));
        if (dueDay is < 0 or > 31) throw new ArgumentException(Lang.Pick(
            "Ngày đến hạn phải từ 1 đến 31.",
            "Due day must be between 1 and 31."));
    }

    private static int? DayOrNull(int? day) => day is > 0 ? day : null;

    private static List<Guid> Distinct(List<Guid>? ids)
    {
        var distinct = (ids ?? []).Distinct().ToList();
        if (distinct.Count > MaxHiddenCategories)
            throw new ArgumentException(Lang.Pick(
                "Danh sách danh mục bị tắt quá dài.",
                "The list of hidden categories is too long."));
        return distinct;
    }

    /// <summary>
    /// Kiểm ở đây thay vì để Postgres chặn: lỗi cột quá dài (22001) không nói được
    /// trường nào, còn thông điệp ở đây thì rõ ràng và bằng tiếng Việt.
    /// </summary>
    private static void EnsureNoteFits(string? note)
    {
        if (note is { Length: > MaxNoteLength })
            throw new ArgumentException(Lang.Pick(
                $"Ghi chú không được dài quá {MaxNoteLength} ký tự.",
                $"Notes can't be longer than {MaxNoteLength} characters."));
    }

    /// <summary>
    /// Cột <c>TargetDate</c> là <c>timestamp with time zone</c>; Npgsql từ chối
    /// <c>DateTime</c> có <c>Kind=Unspecified</c>. Server không đoán hộ được múi giờ.
    /// </summary>
    private static void EnsureHasTimeZone(DateTime value, string field)
    {
        if (value.Kind == DateTimeKind.Unspecified)
            throw new ArgumentException(Lang.Pick(
                $"{field} phải kèm múi giờ, ví dụ 2026-08-22T10:00:00Z.",
                $"{field} must include a time zone, for example 2026-08-22T10:00:00Z."));
    }

    /// <summary>
    /// Ví của người khác không bao giờ là ví mặc định của mình, và không cộng vào tổng tài
    /// sản của mình — tiền đó đã nằm trong tổng của chủ ví.
    /// </summary>
    private WalletDto MapSharedWalletToDto(WalletShare share, Wallet wallet, decimal netAmount)
    {
        var dto = MapWalletToDto(wallet, netAmount);
        dto.IsDefault = false;
        dto.ExcludeFromTotal = true;
        dto.SortOrder = null;
        dto.SharePermission = (int)share.Permission;
        dto.HasOtherRecorders = true;
        dto.OwnerName = wallet.Customer?.FullName;
        return dto;
    }

    private WalletDto MapWalletToDto(Wallet wallet, decimal netAmount)
    {
        var balance = wallet.InitialBalance + netAmount;
        var today = _guard.Zone.Today(DateTime.UtcNow);

        var dto = new WalletDto
        {
            Id = wallet.Id,
            CustomerId = wallet.CustomerId,
            Name = wallet.Name,
            InitialBalance = wallet.InitialBalance,
            Balance = balance,
            Currency = wallet.Currency,
            Color = wallet.Color,
            Icon = wallet.Icon,
            WalletType = (int)wallet.WalletType,
            BankName = wallet.BankName,
            Note = wallet.Note,
            IsDefault = wallet.IsDefault,
            IsActive = wallet.IsActive,
            ExcludeFromTotal = wallet.ExcludeFromTotal,
            CreatedAt = wallet.CreatedAt,
            TargetAmount = wallet.TargetAmount,
            TargetDate = wallet.TargetDate,
            CreditLimit = wallet.CreditLimit,
            StatementDay = wallet.StatementDay,
            PaymentDueDay = wallet.PaymentDueDay,
            AvailableCredit = wallet.CreditLimit + balance,
            NextDueDate = wallet.PaymentDueDay is { } dueDay
                ? CreditCycle.NextDueDate(today, dueDay)
                : null,
            SortOrder = wallet.SortOrder,
            HiddenCategoryIds = wallet.HiddenCategoryIds
        };

        if (wallet.TargetAmount is { } target && target > 0)
        {
            var remaining = Math.Max(0, target - balance);
            int? daysLeft = wallet.TargetDate.HasValue
                ? DateOnly.FromDateTime(wallet.TargetDate.Value).DayNumber - today.DayNumber
                : null;

            var status = EffectiveGoalStatus(remaining, daysLeft);

            dto.RemainingAmount = remaining;
            dto.ProgressPercent = Math.Min(100, Math.Round(balance / target * 100, 2));
            dto.DaysLeft = daysLeft;
            dto.MonthlyContributionNeeded = MonthlyNeeded(remaining, daysLeft);
            dto.GoalStatus = (int)status;
            dto.GoalStatusName = GoalStatusName(status);
        }

        return dto;
    }

    /// <summary>Đủ tiền là hoàn thành dù đã quá hạn; quá hạn mà chưa đủ mới tính là trễ.</summary>
    private static GoalStatus EffectiveGoalStatus(decimal remaining, int? daysLeft)
    {
        if (remaining <= 0) return GoalStatus.Completed;
        if (daysLeft.HasValue && daysLeft.Value < 0) return GoalStatus.Expired;
        return GoalStatus.InProgress;
    }

    private static string GoalStatusName(GoalStatus status) => status switch
    {
        GoalStatus.Completed => Lang.Pick("Hoàn thành", "Completed"),
        GoalStatus.Expired => Lang.Pick("Quá hạn", "Overdue"),
        _ => Lang.Pick("Đang thực hiện", "In progress")
    };

    /// <summary>Chia đều phần còn thiếu cho số tháng còn lại, tối thiểu một tháng.</summary>
    private static decimal? MonthlyNeeded(decimal remaining, int? daysLeft)
    {
        if (remaining <= 0 || daysLeft is null || daysLeft <= 0) return null;

        var months = Math.Max(1, Math.Ceiling(daysLeft.Value / 30.0));
        return Math.Round(remaining / (decimal)months, 0);
    }
}
