using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface ICategoryRepository
{
    Task<Category?> GetByIdAsync(Guid id);
    Task<IEnumerable<Category>> GetAllAsync();
    Task<IEnumerable<Category>> GetByGroupIdAsync(Guid groupId);
    Task<IEnumerable<Category>> GetByTransactionTypeAsync(int transactionType);
    Task<Category> AddAsync(Category category);
    Task UpdateAsync(Category category);
    Task DeleteAsync(Guid id);
}