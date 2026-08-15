using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IBudgetRepository
{
    Task<Budget?> GetByIdAsync(Guid id);
    Task<IEnumerable<Budget>> GetByBookIdAsync(Guid bookId);
    Task<IEnumerable<Budget>> GetByMonthYearAsync(Guid bookId, int month, int year);
    Task<Budget?> GetByBookAndCategoryAsync(Guid bookId, Guid categoryId, int month, int year);
    Task<Budget> AddAsync(Budget budget);
    Task UpdateAsync(Budget budget);
    Task DeleteAsync(Guid id);
}