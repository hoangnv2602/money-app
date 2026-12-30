using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Devices;

public class CustomerDeviceRepository : ICustomerDeviceRepository
{
    private readonly AppDbContext _context;

    public CustomerDeviceRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<CustomerDevice?> GetByIdAsync(Guid id)
        => await _context.CustomerDevices.FirstOrDefaultAsync(d => d.Id == id);

    public async Task<CustomerDevice?> GetByDeviceIdAsync(Guid customerId, string deviceId)
        => await _context.CustomerDevices
            .FirstOrDefaultAsync(d => d.CustomerId == customerId && d.DeviceId == deviceId);

    public async Task<List<CustomerDevice>> GetActiveByCustomerIdAsync(Guid customerId)
        => await _context.CustomerDevices
            .Where(d => d.CustomerId == customerId && d.RevokedAt == null)
            .OrderByDescending(d => d.LastSeenAt)
            .ToListAsync();

    public async Task<CustomerDevice> AddAsync(CustomerDevice device)
    {
        _context.CustomerDevices.Add(device);
        await _context.SaveChangesAsync();
        return device;
    }

    public async Task UpdateAsync(CustomerDevice device)
    {
        _context.CustomerDevices.Update(device);
        await _context.SaveChangesAsync();
    }
}
