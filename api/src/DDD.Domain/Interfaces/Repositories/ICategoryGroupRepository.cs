using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface ICategoryGroupRepository
{
    Task<CategoryGroup?> GetByIdAsync(Guid id);
    Task<IEnumerable<CategoryGroup>> GetAllAsync();
    Task<(IEnumerable<CategoryGroup> items, int total)> GetAllPagedAsync(int page = 1, int pageSize = 10, string? search = null);
    Task<IEnumerable<CategoryGroup>> GetWithChildrenAsync();
    Task<CategoryGroup> AddAsync(CategoryGroup categoryGroup);
    Task UpdateAsync(CategoryGroup categoryGroup);
    Task DeleteAsync(Guid id);
}