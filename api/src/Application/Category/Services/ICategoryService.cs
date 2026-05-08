using Api.Src.Application.Category.DTOs;
using Api.Shared.Application.Common;

namespace Api.Src.Application.Category.Services;

public interface ICategoryService
{
    Task<Result<CategoryGroupDto>> CreateGroupAsync(CreateCategoryGroupRequest request, CancellationToken ct = default);
    Task<Result<CategoryGroupDto>> UpdateGroupAsync(int id, UpdateCategoryGroupRequest request, CancellationToken ct = default);
    Task<Result<IEnumerable<CategoryGroupListDto>>> GetAllGroupsAsync(CancellationToken ct = default);
    Task<Result<CategoryGroupDto>> GetGroupByIdAsync(int id, CancellationToken ct = default);
    Task<Result> DeleteGroupAsync(int id, CancellationToken ct = default);

    Task<Result<CategoryDto>> CreateCategoryAsync(CreateCategoryRequest request, CancellationToken ct = default);
    Task<Result<CategoryDto>> UpdateCategoryAsync(int id, UpdateCategoryRequest request, CancellationToken ct = default);
    Task<Result<IEnumerable<CategoryDto>>> GetAllCategoriesAsync(CancellationToken ct = default);
    Task<Result<IEnumerable<CategoryDto>>> GetCategoriesByGroupIdAsync(int groupId, CancellationToken ct = default);
    Task<Result<CategoryDto>> GetCategoryByIdAsync(int id, CancellationToken ct = default);
    Task<Result> DeleteCategoryAsync(int id, CancellationToken ct = default);
}
