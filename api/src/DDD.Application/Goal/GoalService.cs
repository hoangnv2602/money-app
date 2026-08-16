using DDD.Application.Common;
using DDD.Application.Contracts.Goal;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using GoalEntity = DDD.Domain.Entities.Goal;

namespace DDD.Application.Goal;

/// <summary>
/// Mục tiêu tiết kiệm ("mua xe", "quỹ dự phòng"...).
///
/// Tiến độ lấy từ số dư của ví gắn kèm chứ không lưu thành một cột riêng: lưu riêng thì
/// người dùng gửi tiền vào ví xong, con số ở mục tiêu vẫn đứng yên và hai bên lệch nhau.
/// </summary>
public class GoalService : IGoalService
{
    private const string DefaultCurrency = "VND";

    private readonly IGoalRepository _goalRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly ITransactionRepository _transactionRepository;
    private readonly ResourceGuard _guard;

    public GoalService(
        IGoalRepository goalRepository,
        IWalletRepository walletRepository,
        ITransactionRepository transactionRepository,
        ResourceGuard guard)
    {
        _goalRepository = goalRepository;
        _walletRepository = walletRepository;
        _transactionRepository = transactionRepository;
        _guard = guard;
    }

    public async Task<List<GoalDto>> GetMineAsync()
    {
        var customerId = _guard.RequireCustomerId();
        var goals = (await _goalRepository.GetByCustomerIdAsync(customerId)).ToList();

        var result = new List<GoalDto>();
        foreach (var goal in goals)
        {
            result.Add(await MapAsync(goal));
        }

        // Mục tiêu đang theo đuổi lên trước, đã xong/huỷ xuống cuối; cùng nhóm thì gần
        // hạn hơn đứng trước.
        return result
            .OrderBy(g => g.Status == (int)GoalStatus.InProgress ? 0 : 1)
            .ThenBy(g => g.TargetDate ?? DateTime.MaxValue)
            .ToList();
    }

    public async Task<GoalDto?> GetByIdAsync(Guid id)
    {
        var goal = await _goalRepository.GetByIdAsync(id);
        if (goal == null) return null;

        _guard.EnsureCustomer(goal.CustomerId);
        return await MapAsync(goal);
    }

    public async Task<GoalDto> CreateAsync(CreateGoalRequest request)
    {
        var customerId = _guard.RequireCustomerId();

        if (string.IsNullOrWhiteSpace(request.Name))
            throw new ArgumentException("Tên mục tiêu không được để trống.");

        if (request.TargetAmount <= 0)
            throw new ArgumentException("Số tiền mục tiêu phải lớn hơn 0.");

        if (request.WalletId.HasValue)
            await _guard.EnsureWalletAsync(request.WalletId.Value);

        var goal = new GoalEntity
        {
            CustomerId = customerId,
            WalletId = request.WalletId,
            Name = request.Name.Trim(),
            Description = request.Description,
            TargetAmount = request.TargetAmount,
            TargetDate = request.TargetDate,
            Status = GoalStatus.InProgress,
            IsActive = true
        };

        await _goalRepository.AddAsync(goal);
        return await MapAsync(goal);
    }

    public async Task<GoalDto> UpdateAsync(Guid id, UpdateGoalRequest request)
    {
        var goal = await _goalRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Goal not found");

        _guard.EnsureCustomer(goal.CustomerId);

        if (request.Name != null)
        {
            if (string.IsNullOrWhiteSpace(request.Name))
                throw new ArgumentException("Tên mục tiêu không được để trống.");

            goal.Name = request.Name.Trim();
        }

        if (request.Description != null) goal.Description = request.Description;

        if (request.TargetAmount.HasValue)
        {
            if (request.TargetAmount.Value <= 0)
                throw new ArgumentException("Số tiền mục tiêu phải lớn hơn 0.");

            goal.TargetAmount = request.TargetAmount.Value;
        }

        if (request.WalletId.HasValue)
        {
            await _guard.EnsureWalletAsync(request.WalletId.Value);
            goal.WalletId = request.WalletId.Value;
        }

        if (request.TargetDate.HasValue) goal.TargetDate = request.TargetDate.Value;

        if (request.Status.HasValue)
        {
            if (!Enum.IsDefined(typeof(GoalStatus), request.Status.Value))
                throw new ArgumentException($"Trạng thái không hợp lệ: {request.Status.Value}.");

            goal.Status = (GoalStatus)request.Status.Value;
        }

        if (request.IsActive.HasValue) goal.IsActive = request.IsActive.Value;

        goal.UpdatedAt = DateTime.UtcNow;
        await _goalRepository.UpdateAsync(goal);

        return await MapAsync(goal);
    }

    public async Task DeleteAsync(Guid id)
    {
        var goal = await _goalRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Goal not found");

        _guard.EnsureCustomer(goal.CustomerId);
        await _goalRepository.DeleteAsync(id);
    }

    private async Task<GoalDto> MapAsync(GoalEntity goal)
    {
        var wallet = goal.WalletId.HasValue
            ? await _walletRepository.GetByIdAsync(goal.WalletId.Value)
            : null;

        // Số tích luỹ = số dư hiện tại của ví: số dư ban đầu cộng tổng phát sinh.
        var current = 0m;
        if (wallet != null)
        {
            var net = await _transactionRepository.GetNetAmountByWalletIdAsync(wallet.Id);
            current = wallet.InitialBalance + net;
        }

        var remaining = Math.Max(0, goal.TargetAmount - current);
        var now = DateTime.UtcNow;

        int? daysLeft = goal.TargetDate.HasValue
            ? (int)Math.Ceiling((goal.TargetDate.Value.Date - now.Date).TotalDays)
            : null;

        return new GoalDto
        {
            Id = goal.Id,
            Name = goal.Name,
            Description = goal.Description,
            WalletId = goal.WalletId,
            WalletName = wallet?.Name,
            Currency = wallet?.Currency ?? DefaultCurrency,
            TargetAmount = goal.TargetAmount,
            CurrentAmount = current,
            RemainingAmount = remaining,
            ProgressPercent = goal.TargetAmount <= 0
                ? 0
                : Math.Min(100, Math.Round(current / goal.TargetAmount * 100, 2)),
            TargetDate = goal.TargetDate,
            DaysLeft = daysLeft,
            MonthlyContributionNeeded = MonthlyNeeded(remaining, daysLeft),
            Status = (int)EffectiveStatus(goal, remaining, daysLeft),
            StatusName = StatusName(EffectiveStatus(goal, remaining, daysLeft)),
            IsActive = goal.IsActive,
            CreatedAt = goal.CreatedAt
        };
    }

    /// <summary>
    /// Trạng thái hiển thị được suy ra chứ không chờ ai bấm nút: đủ tiền là hoàn thành,
    /// quá hạn mà chưa đủ là trễ hạn. Trạng thái do người dùng đặt (đã huỷ) vẫn được giữ.
    /// </summary>
    private static GoalStatus EffectiveStatus(GoalEntity goal, decimal remaining, int? daysLeft)
    {
        if (goal.Status == GoalStatus.Cancelled) return GoalStatus.Cancelled;
        if (remaining <= 0) return GoalStatus.Completed;
        if (daysLeft.HasValue && daysLeft.Value < 0) return GoalStatus.Expired;

        return GoalStatus.InProgress;
    }

    private static string StatusName(GoalStatus status) => status switch
    {
        GoalStatus.Completed => "Hoàn thành",
        GoalStatus.Expired => "Quá hạn",
        GoalStatus.Cancelled => "Đã huỷ",
        _ => "Đang thực hiện"
    };

    /// <summary>Chia đều phần còn thiếu cho số tháng còn lại, tối thiểu một tháng.</summary>
    private static decimal? MonthlyNeeded(decimal remaining, int? daysLeft)
    {
        if (remaining <= 0 || daysLeft is null || daysLeft <= 0) return null;

        var months = Math.Max(1, Math.Ceiling(daysLeft.Value / 30.0));
        return Math.Round(remaining / (decimal)months, 0);
    }
}
