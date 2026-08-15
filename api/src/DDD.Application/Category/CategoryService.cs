using DDD.Application.Common;
using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Contracts.Category;

namespace DDD.Application.Category;

public class CategoryService : ICategoryService
{
    private readonly ICategoryGroupRepository _categoryGroupRepository;
    private readonly ICategoryRepository _categoryRepository;

    private readonly ResourceGuard _guard;

    public CategoryService(
        ICategoryGroupRepository categoryGroupRepository,
        ICategoryRepository categoryRepository,
        ResourceGuard guard)
    {
        _categoryGroupRepository = categoryGroupRepository;
        _categoryRepository = categoryRepository;
        _guard = guard;
    }

    public async Task<List<CategoryGroupDto>> GetAllCategoryGroupsAsync()
    {
        var groups = await _categoryGroupRepository.GetAllAsync();
        return groups.Select(MapGroupToDto).ToList();
    }

    public async Task<(IEnumerable<CategoryGroupDto> items, int total)> GetAllCategoryGroupsPagedAsync(int page = 1, int pageSize = 10, string? search = null)
    {
        _guard.EnsureAdmin();

        var (groups, total) = await _categoryGroupRepository.GetAllPagedAsync(page, pageSize, search);
        return (groups.Select(MapGroupToDto), total);
    }

    public async Task<CategoryGroupDto?> GetCategoryGroupByIdAsync(Guid id)
    {
        var group = await _categoryGroupRepository.GetByIdAsync(id);
        return group == null ? null : MapGroupToDto(group);
    }

    public async Task<CategoryGroupDto> CreateCategoryGroupAsync(CreateCategoryGroupRequest request)
    {
        _guard.EnsureAdmin();

        var group = new Domain.Entities.CategoryGroup
        {
            Name = request.Name,
            Color = request.Color,
            Icon = request.Icon,
            ParentId = request.ParentId,
            SortOrder = request.SortOrder
        };

        await _categoryGroupRepository.AddAsync(group);
        return MapGroupToDto(group);
    }

    public async Task<CategoryGroupDto> UpdateCategoryGroupAsync(Guid id, UpdateCategoryGroupRequest request)
    {
        _guard.EnsureAdmin();

        var group = await _categoryGroupRepository.GetByIdAsync(id);
        if (group == null) throw new InvalidOperationException("Category group not found");

        if (request.Name != null) group.Name = request.Name;
        if (request.Color != null) group.Color = request.Color;
        if (request.Icon != null) group.Icon = request.Icon;
        if (request.SortOrder.HasValue) group.SortOrder = request.SortOrder;

        await _categoryGroupRepository.UpdateAsync(group);
        return MapGroupToDto(group);
    }

    public async Task DeleteCategoryGroupAsync(Guid id)
    {
        _guard.EnsureAdmin();

        await _categoryGroupRepository.DeleteAsync(id);
    }

    public async Task<List<CategoryDto>> GetAllCategoriesAsync()
    {
        var categories = await _categoryRepository.GetAllAsync();
        return categories.Select(MapCategoryToDto).ToList();
    }

    public async Task<CategoryDto?> GetCategoryByIdAsync(Guid id)
    {
        var category = await _categoryRepository.GetByIdAsync(id);
        return category == null ? null : MapCategoryToDto(category);
    }

    public async Task<List<CategoryDto>> GetCategoriesByGroupIdAsync(Guid groupId)
    {
        var categories = await _categoryRepository.GetByGroupIdAsync(groupId);
        return categories.Select(MapCategoryToDto).ToList();
    }

    public async Task<CategoryDto> CreateCategoryAsync(CreateCategoryRequest request)
    {
        _guard.EnsureAdmin();

        var category = new Domain.Entities.Category
        {
            Name = request.Name,
            Color = request.Color,
            Icon = request.Icon,
            CategoryGroupId = request.CategoryGroupId,
            TransactionType = request.TransactionType,
            SortOrder = request.SortOrder,
            IsActive = true
        };

        await _categoryRepository.AddAsync(category);
        return MapCategoryToDto(category);
    }

    public async Task<CategoryDto> UpdateCategoryAsync(Guid id, UpdateCategoryRequest request)
    {
        _guard.EnsureAdmin();

        var category = await _categoryRepository.GetByIdAsync(id);
        if (category == null) throw new InvalidOperationException("Category not found");

        if (request.Name != null) category.Name = request.Name;
        if (request.Color != null) category.Color = request.Color;
        if (request.Icon != null) category.Icon = request.Icon;
        if (request.SortOrder.HasValue) category.SortOrder = request.SortOrder;
        if (request.IsActive.HasValue) category.IsActive = request.IsActive.Value;

        await _categoryRepository.UpdateAsync(category);
        return MapCategoryToDto(category);
    }

    public async Task DeleteCategoryAsync(Guid id)
    {
        _guard.EnsureAdmin();

        await _categoryRepository.DeleteAsync(id);
    }

    private static CategoryGroupDto MapGroupToDto(Domain.Entities.CategoryGroup group)
    {
        return new CategoryGroupDto
        {
            Id = group.Id,
            Name = group.Name,
            Color = group.Color,
            Icon = group.Icon,
            ParentId = group.ParentId,
            SortOrder = group.SortOrder,
            CreatedAt = group.CreatedAt,
            Children = group.Children?.Select(MapGroupToDto).ToList() ?? new(),
            Categories = group.Categories?.Select(MapCategoryToDto).ToList() ?? new()
        };
    }

    private static CategoryDto MapCategoryToDto(Domain.Entities.Category category)
    {
        return new CategoryDto
        {
            Id = category.Id,
            Name = category.Name,
            Color = category.Color,
            Icon = category.Icon,
            CategoryGroupId = category.CategoryGroupId,
            TransactionType = category.TransactionType,
            IsActive = category.IsActive,
            SortOrder = category.SortOrder
        };
    }
}