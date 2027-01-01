using DDD.AdminUsers;

namespace DDD.Categories;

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

    /// <summary>
    /// Gộp danh mục riêng <paramref name="id"/> vào một danh mục khác cùng loại. Giao dịch,
    /// danh mục con, giao dịch định kỳ và ngân sách đi theo; ngân sách trùng kỳ với ngân sách
    /// của danh mục đích thì bỏ. Không hoàn tác được. Trả về danh mục đích.
    /// </summary>
    /// <exception cref="ArgumentException">Hai danh mục không gộp được với nhau.</exception>
    /// <exception cref="KeyNotFoundException">Không có danh mục cần gộp.</exception>
    Task<CategoryDto> MergeCategoryAsync(Guid id, MergeCategoryRequest request);

    /// <summary>Số giao dịch đã ghi của từng danh mục, để xếp danh mục hay dùng lên trước.</summary>
    Task<IReadOnlyDictionary<Guid, int>> GetMyUsageAsync();
}
