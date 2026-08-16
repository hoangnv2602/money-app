using DDD.Application.Contracts.Category;

namespace DDD.Application.Category;

public interface ICategoryService
{
    Task<List<CategoryGroupDto>> GetAllCategoryGroupsAsync();
    Task<(IEnumerable<CategoryGroupDto> items, int total)> GetAllCategoryGroupsPagedAsync(int page = 1, int pageSize = 10, string? search = null);
    Task<CategoryGroupDto?> GetCategoryGroupByIdAsync(Guid id);
    Task<CategoryGroupDto> CreateCategoryGroupAsync(CreateCategoryGroupRequest request);
    Task<CategoryGroupDto> UpdateCategoryGroupAsync(Guid id, UpdateCategoryGroupRequest request);
    Task DeleteCategoryGroupAsync(Guid id);

    /// <summary>Danh mục hệ thống cộng danh mục riêng của người đang đăng nhập.</summary>
    Task<List<CategoryDto>> GetAllCategoriesAsync();

    Task<CategoryDto?> GetCategoryByIdAsync(Guid id);
    Task<List<CategoryDto>> GetCategoriesByGroupIdAsync(Guid groupId);

    /// <summary>
    /// Admin tạo danh mục hệ thống dùng chung; customer tạo danh mục riêng của mình.
    /// </summary>
    Task<CategoryDto> CreateCategoryAsync(CreateCategoryRequest request);

    Task<CategoryDto> UpdateCategoryAsync(Guid id, UpdateCategoryRequest request);
    Task DeleteCategoryAsync(Guid id);
}
