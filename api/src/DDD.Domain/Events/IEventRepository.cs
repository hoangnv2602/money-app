namespace DDD.Events;

public interface IEventRepository
{
    Task<Event?> GetByIdAsync(Guid id);
    Task<IReadOnlyList<Event>> GetByCustomerIdAsync(Guid customerId);

    /// <summary>Sự kiện gắn với ví mà người này đang được chia sẻ, kèm chủ sự kiện.</summary>
    Task<IReadOnlyList<Event>> GetSharedWithAsync(Guid customerId);

    /// <summary>
    /// Phát sinh tới lúc này của mọi sự kiện một người thấy được. Sự kiện của người khác chỉ tính khoản nằm trong
    /// đúng ví được chia sẻ. Khoản không tính vào báo cáo vẫn có mặt:
    /// người dùng mở sự kiện để biết dịp đó tốn bao nhiêu.
    /// </summary>
    Task<IReadOnlyList<EventFlowRow>> GetFlowsAsync(Guid customerId);

    Task AddAsync(Event entity);
    Task UpdateAsync(Event entity);

    /// <summary>Xoá sự kiện và gỡ nó khỏi các giao dịch; giao dịch vẫn còn nguyên.</summary>
    Task DeleteAsync(Guid id);
}
