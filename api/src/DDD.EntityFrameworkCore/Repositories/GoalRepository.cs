using Microsoft.EntityFrameworkCore;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Repositories;

public class GoalRepository : IGoalRepository
{
    private readonly AppDbContext _context;

    public GoalRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Goal?> GetByIdAsync(Guid id)
    {
        return await _context.Goals
            .Include(g => g.Wallet)
            .FirstOrDefaultAsync(g => g.Id == id);
    }

    public async Task<IEnumerable<Goal>> GetByCustomerIdAsync(Guid customerId)
    {
        return await _context.Goals
            .Where(g => g.CustomerId == customerId)
            .Include(g => g.Wallet)
            .OrderByDescending(g => g.CreatedAt)
            .ToListAsync();
    }

    public async Task<IEnumerable<Goal>> GetActiveByCustomerIdAsync(Guid customerId)
    {
        return await _context.Goals
            .Where(g => g.CustomerId == customerId && g.IsActive && g.Status == GoalStatus.InProgress)
            .Include(g => g.Wallet)
            .OrderBy(g => g.TargetDate)
            .ToListAsync();
    }

    public async Task<Goal> AddAsync(Goal goal)
    {
        _context.Goals.Add(goal);
        await _context.SaveChangesAsync();
        return goal;
    }

    public async Task UpdateAsync(Goal goal)
    {
        goal.UpdatedAt = DateTime.UtcNow;
        _context.Goals.Update(goal);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var goal = await _context.Goals.FindAsync(id);
        if (goal != null)
        {
            _context.Goals.Remove(goal);
            await _context.SaveChangesAsync();
        }
    }
}