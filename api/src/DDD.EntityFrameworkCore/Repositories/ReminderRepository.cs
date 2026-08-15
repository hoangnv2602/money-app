using Microsoft.EntityFrameworkCore;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Repositories;

public class ReminderRepository : IReminderRepository
{
    private readonly AppDbContext _context;

    public ReminderRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Reminder?> GetByIdAsync(Guid id)
    {
        return await _context.Reminders.FirstOrDefaultAsync(r => r.Id == id);
    }

    public async Task<IEnumerable<Reminder>> GetByCustomerIdAsync(Guid customerId)
    {
        return await _context.Reminders
            .Where(r => r.CustomerId == customerId)
            .OrderBy(r => r.RemindAt)
            .ToListAsync();
    }

    public async Task<IEnumerable<Reminder>> GetPendingAsync(DateTime asOfDate)
    {
        return await _context.Reminders
            .Where(r => r.IsActive && !r.IsSent && r.RemindAt <= asOfDate)
            .Include(r => r.Customer)
            .ToListAsync();
    }

    public async Task<Reminder> AddAsync(Reminder reminder)
    {
        _context.Reminders.Add(reminder);
        await _context.SaveChangesAsync();
        return reminder;
    }

    public async Task UpdateAsync(Reminder reminder)
    {
        _context.Reminders.Update(reminder);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var reminder = await _context.Reminders.FindAsync(id);
        if (reminder != null)
        {
            _context.Reminders.Remove(reminder);
            await _context.SaveChangesAsync();
        }
    }

    public async Task MarkAsSentAsync(Guid id)
    {
        var reminder = await _context.Reminders.FindAsync(id);
        if (reminder != null)
        {
            reminder.IsSent = true;
            await _context.SaveChangesAsync();
        }
    }
}