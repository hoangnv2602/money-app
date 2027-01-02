namespace DDD.Events;

public interface IEventService
{
    /// <summary>Sự kiện của mình và của các ví người khác chia sẻ cho mình, bắt đầu gần nhất trước.</summary>
    Task<List<EventDto>> GetMineAsync();

    /// <summary>Đã thu, đã chi của từng sự kiện, tách theo loại tiền.</summary>
    Task<List<EventTotalsDto>> GetTotalsAsync();

    Task<EventDto?> GetByIdAsync(Guid id);

    /// <exception cref="ArgumentException">Thiếu tên, hoặc ngày kết thúc trước ngày bắt đầu.</exception>
    Task<EventDto> CreateAsync(CreateEventRequest request);

    /// <exception cref="ArgumentException">Tên trống, hoặc ngày kết thúc trước ngày bắt đầu.</exception>
    Task<EventDto> UpdateAsync(Guid id, UpdateEventRequest request);

    Task DeleteAsync(Guid id);
}
