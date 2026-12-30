namespace DDD.Devices;

public interface ICustomerDeviceRepository
{
    Task<CustomerDevice?> GetByIdAsync(Guid id);

    /// <summary>Kể cả thiết bị đã bị thu hồi — đăng nhập lại thì dùng lại chính dòng đó.</summary>
    Task<CustomerDevice?> GetByDeviceIdAsync(Guid customerId, string deviceId);

    /// <summary>Chỉ thiết bị đang chiếm hạn mức, mới hoạt động xếp trước.</summary>
    Task<List<CustomerDevice>> GetActiveByCustomerIdAsync(Guid customerId);

    Task<CustomerDevice> AddAsync(CustomerDevice device);
    Task UpdateAsync(CustomerDevice device);
}
