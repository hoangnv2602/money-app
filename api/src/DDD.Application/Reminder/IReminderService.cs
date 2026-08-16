using DDD.Application.Contracts.Reminder;

namespace DDD.Application.Reminder;

public interface IReminderService
{
    /// <summary>
    /// Lời nhắc của người đang đăng nhập. Sắp tới xếp trước, đã xong/đã tắt xuống cuối.
    /// </summary>
    Task<List<ReminderDto>> GetMineAsync(bool includeDone = true);

    Task<ReminderDto?> GetByIdAsync(Guid id);
    Task<ReminderDto> CreateAsync(CreateReminderRequest request);
    Task<ReminderDto> UpdateAsync(Guid id, UpdateReminderRequest request);
    Task DeleteAsync(Guid id);
}
