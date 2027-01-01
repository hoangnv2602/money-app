using DDD.Budgets;
using DDD.Common;
using DDD.Localization;
using DDD.RecurringRules;
using DDD.Wallets;

namespace DDD.Reminders;

/// <summary>
/// Nhắc nhở của người dùng.
///
/// <see cref="Reminder.RelatedId"/> trỏ được tới nhiều bảng nên không có FK: service
/// phải tự kiểm tra bản ghi có thật và có thuộc về người này không, nếu không thì gán id
/// của người khác vào là lộ tên bản ghi đó ra ngoài.
/// </summary>
public class ReminderService : IReminderService
{
    private readonly IReminderRepository _reminderRepository;
    private readonly IBudgetRepository _budgetRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly IRecurringRuleRepository _recurringRuleRepository;
    private readonly ResourceGuard _guard;

    public ReminderService(
        IReminderRepository reminderRepository,
        IBudgetRepository budgetRepository,
        IWalletRepository walletRepository,
        IRecurringRuleRepository recurringRuleRepository,
        ResourceGuard guard)
    {
        _reminderRepository = reminderRepository;
        _budgetRepository = budgetRepository;
        _walletRepository = walletRepository;
        _recurringRuleRepository = recurringRuleRepository;
        _guard = guard;
    }

    public async Task<List<ReminderDto>> GetMineAsync(bool includeDone = true)
    {
        var customerId = _guard.RequireCustomerId();
        var reminders = (await _reminderRepository.GetByCustomerIdAsync(customerId)).ToList();

        if (!includeDone)
            reminders = reminders.Where(r => r.IsActive && !r.IsSent).ToList();

        var result = new List<ReminderDto>();
        foreach (var reminder in reminders)
        {
            result.Add(await MapAsync(reminder));
        }

        // Việc chưa xong lên trước, tới hạn sớm nhất đứng đầu (nên quá hạn nằm trên cùng);
        // việc đã xong xuống cuối, mới nhất trước.
        return result
            .OrderBy(r => IsPending(r) ? 0 : 1)
            .ThenBy(r => IsPending(r) ? r.RemindAt : DateTime.MaxValue)
            .ThenByDescending(r => r.RemindAt)
            .ToList();
    }

    public async Task<ReminderDto?> GetByIdAsync(Guid id)
    {
        var reminder = await _reminderRepository.GetByIdAsync(id);
        if (reminder == null) return null;

        _guard.EnsureCustomer(reminder.CustomerId);
        return await MapAsync(reminder);
    }

    public async Task<ReminderDto> CreateAsync(CreateReminderRequest request)
    {
        var customerId = _guard.RequireCustomerId();

        if (request.Id is { } id && await _reminderRepository.GetByIdAsync(id) is { } existing)
        {
            _guard.EnsureCustomer(existing.CustomerId);
            return await MapAsync(existing);
        }

        if (string.IsNullOrWhiteSpace(request.Title))
            throw new ArgumentException(Lang.Pick("Tiêu đề nhắc nhở không được để trống.", "Reminder title can't be empty."));

        if (request.RemindAt == default)
            throw new ArgumentException(Lang.Pick("Thời điểm nhắc không được để trống.", "Reminder time can't be empty."));

        var type = ParseType(request.ReminderType);
        await EnsureRelatedOwnedAsync(type, request.RelatedId);

        var reminder = new Reminder
        {
            Id = request.Id ?? Guid.NewGuid(),
            CustomerId = customerId,
            Title = request.Title.Trim(),
            Message = request.Message,
            ReminderType = type,
            RelatedId = request.RelatedId,
            RemindAt = request.RemindAt,
            IsSent = false,
            IsActive = true
        };

        await _reminderRepository.AddAsync(reminder);
        return await MapAsync(reminder);
    }

    public async Task<ReminderDto> UpdateAsync(Guid id, UpdateReminderRequest request)
    {
        var reminder = await _reminderRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy nhắc nhở.", "Reminder not found."));

        _guard.EnsureCustomer(reminder.CustomerId);

        if (request.Title != null)
        {
            if (string.IsNullOrWhiteSpace(request.Title))
                throw new ArgumentException(Lang.Pick("Tiêu đề nhắc nhở không được để trống.", "Reminder title can't be empty."));

            reminder.Title = request.Title.Trim();
        }

        if (request.Message != null) reminder.Message = request.Message;

        if (request.RemindAt.HasValue && request.RemindAt.Value != reminder.RemindAt)
        {
            reminder.RemindAt = request.RemindAt.Value;

            // Dời sang mốc mới thì lời nhắc sống lại, nếu không nó dời xong vẫn nằm im
            // trong nhóm "đã xong". Chỉ so mốc mới khác mốc cũ mới đổi, để sửa mỗi tiêu đề
            // không vô tình bật lại việc đã làm xong.
            reminder.IsSent = false;
            reminder.NotifiedAt = null;
        }

        if (request.IsSent.HasValue) reminder.IsSent = request.IsSent.Value;
        if (request.IsActive.HasValue) reminder.IsActive = request.IsActive.Value;

        await _reminderRepository.UpdateAsync(reminder);
        return await MapAsync(reminder);
    }

    public async Task DeleteAsync(Guid id)
    {
        var reminder = await _reminderRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy nhắc nhở.", "Reminder not found."));

        _guard.EnsureCustomer(reminder.CustomerId);
        await _reminderRepository.DeleteAsync(id);
    }

    private static bool IsPending(ReminderDto dto) => dto.IsActive && !dto.IsSent;

    private static ReminderType ParseType(int? value)
    {
        if (value is null) return ReminderType.Custom;

        if (!Enum.IsDefined(typeof(ReminderType), value.Value))
            throw new ArgumentException(Lang.Pick(
                $"Loại nhắc nhở không hợp lệ: {value.Value}.",
                $"Invalid reminder type: {value.Value}."));

        return (ReminderType)value.Value;
    }

    private async Task EnsureRelatedOwnedAsync(ReminderType type, Guid? relatedId)
    {
        if (relatedId is null) return;

        switch (type)
        {
            case ReminderType.Budget:
                var budget = await _budgetRepository.GetByIdAsync(relatedId.Value)
                    ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ngân sách.", "Budget not found."));
                _guard.EnsureCustomer(budget.CustomerId);
                break;

            case ReminderType.Goal:
                var wallet = await _walletRepository.GetByIdAsync(relatedId.Value)
                    ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ví.", "Wallet not found."));
                _guard.EnsureCustomer(wallet.CustomerId);
                break;

            case ReminderType.Recurring:
                var rule = await _recurringRuleRepository.GetByIdAsync(relatedId.Value)
                    ?? throw new KeyNotFoundException(Lang.Pick(
                        "Không tìm thấy giao dịch định kỳ.",
                        "Recurring transaction not found."));
                _guard.EnsureCustomer(rule.CustomerId);
                break;
        }
    }

    /// <summary>
    /// Tên bản ghi liên quan. Trả null khi bản ghi đã bị xoá — lời nhắc mồ côi vẫn hiện
    /// được thay vì làm vỡ cả danh sách.
    /// </summary>
    private async Task<string?> RelatedNameAsync(Reminder reminder)
    {
        if (reminder.RelatedId is null) return null;

        return reminder.ReminderType switch
        {
            ReminderType.Budget => (await _budgetRepository.GetByIdAsync(reminder.RelatedId.Value))?.Name,
            ReminderType.Goal => (await _walletRepository.GetByIdAsync(reminder.RelatedId.Value))?.Name,
            ReminderType.Recurring => (await _recurringRuleRepository.GetByIdAsync(reminder.RelatedId.Value))?.Description,
            _ => null
        };
    }

    private async Task<ReminderDto> MapAsync(Reminder reminder)
    {
        var now = DateTime.UtcNow;
        var daysUntil = _guard.Zone.Today(reminder.RemindAt).DayNumber - _guard.Zone.Today(now).DayNumber;

        return new ReminderDto
        {
            Id = reminder.Id,
            Title = reminder.Title,
            Message = reminder.Message,
            ReminderType = (int)reminder.ReminderType,
            ReminderTypeName = TypeName(reminder.ReminderType),
            RelatedId = reminder.RelatedId,
            RelatedName = await RelatedNameAsync(reminder),
            RemindAt = reminder.RemindAt,
            DaysUntil = daysUntil,
            IsOverdue = reminder.IsActive && !reminder.IsSent && reminder.RemindAt < now,
            IsSent = reminder.IsSent,
            IsActive = reminder.IsActive,
            CreatedAt = reminder.CreatedAt
        };
    }

    private static string TypeName(ReminderType type) => type switch
    {
        ReminderType.Budget => Lang.Pick("Ngân sách", "Budget"),
        ReminderType.Bill => Lang.Pick("Hoá đơn", "Bill"),
        ReminderType.Goal => Lang.Pick("Mục tiêu", "Goal"),
        ReminderType.Recurring => Lang.Pick("Định kỳ", "Recurring"),
        _ => Lang.Pick("Tự đặt", "Custom")
    };
}
