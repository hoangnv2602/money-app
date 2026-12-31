namespace DDD.Events;

public interface IEventService
{
    /// <summary>Sự kiện của người đang đăng nhập, bắt đầu gần nhất trước.</summary>
    Task<List<EventDto>> GetMineAsync();

    Task<EventDto?> GetByIdAsync(Guid id);

    /// <exception cref="ArgumentException">Thiếu tên, hoặc ngày kết thúc trước ngày bắt đầu.</exception>
    Task<EventDto> CreateAsync(CreateEventRequest request);

    /// <exception cref="ArgumentException">Tên trống, hoặc ngày kết thúc trước ngày bắt đầu.</exception>
    Task<EventDto> UpdateAsync(Guid id, UpdateEventRequest request);

    Task DeleteAsync(Guid id);
}
