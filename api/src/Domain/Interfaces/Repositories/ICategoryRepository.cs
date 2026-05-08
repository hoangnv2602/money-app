using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface ICategoryGroupRepository
{
    Task<CategoryGroup?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<CategoryGroup?> GetByCodeAsync(string code, CancellationToken ct = default);
    Task<IEnumerable<CategoryGroup>> GetAllAsync(CancellationToken ct = default);
    Task<IEnumerable<CategoryGroup>> GetAllWithCategoriesAsync(CancellationToken ct = default);
    Task<CategoryGroup> AddAsync(CategoryGroup group, CancellationToken ct = default);
    Task UpdateAsync(CategoryGroup group, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
}

public interface ICategoryRepository
{
    Task<Category?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<IEnumerable<Category>> GetAllAsync(CancellationToken ct = default);
    Task<IEnumerable<Category>> GetByGroupIdAsync(int groupId, CancellationToken ct = default);
    Task<IEnumerable<Category>> GetDefaultCategoriesAsync(CancellationToken ct = default);
    Task<Category> AddAsync(Category category, CancellationToken ct = default);
    Task UpdateAsync(Category category, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
    Task<bool> HasTransactionsAsync(int categoryId, CancellationToken ct = default);
}