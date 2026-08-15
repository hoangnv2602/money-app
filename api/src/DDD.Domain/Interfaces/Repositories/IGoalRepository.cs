using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IGoalRepository
{
    Task<Goal?> GetByIdAsync(Guid id);
    Task<IEnumerable<Goal>> GetByCustomerIdAsync(Guid customerId);
    Task<IEnumerable<Goal>> GetActiveByCustomerIdAsync(Guid customerId);
    Task<Goal> AddAsync(Goal goal);
    Task UpdateAsync(Goal goal);
    Task DeleteAsync(Guid id);
}