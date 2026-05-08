using Api.Src.Application.Category.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;
using Api.Shared.Application.Common;

namespace Api.Src.Application.Category.Services;

public class CategoryService : ICategoryService
{
    private readonly ICategoryGroupRepository _categoryGroupRepository;
    private readonly ICategoryRepository _categoryRepository;

    public CategoryService(
        ICategoryGroupRepository categoryGroupRepository,
        ICategoryRepository categoryRepository)
    {
        _categoryGroupRepository = categoryGroupRepository;
        _categoryRepository = categoryRepository;
    }

    public async Task<Result<CategoryGroupDto>> CreateGroupAsync(CreateCategoryGroupRequest request, CancellationToken ct = default)
    {
        var existing = await _categoryGroupRepository.GetByCodeAsync(request.Code, ct);
        if (existing != null)
        {
            return Result<CategoryGroupDto>.Failure("Mã nhóm đã tồn tại", "DUPLICATE_CODE");
        }

        var group = new Api.Src.Domain.Entities.CategoryGroup
        {
            Name = request.Name.Trim(),
            Code = request.Code.Trim().ToLower(),
            Type = request.Type.ToUpper(),
            Description = request.Description?.Trim(),
            IconName = request.IconName,
            Color = request.Color,
            DisplayOrder = request.DisplayOrder,
            IsSystem = false,
            IsDebit = request.IsDebit,
            CreationTime = DateTime.UtcNow
        };

        await _categoryGroupRepository.AddAsync(group, ct);

        return Result<CategoryGroupDto>.Success(MapToGroupDto(group));
    }

    public async Task<Result<CategoryGroupDto>> UpdateGroupAsync(int id, UpdateCategoryGroupRequest request, CancellationToken ct = default)
    {
        var group = await _categoryGroupRepository.GetByIdAsync(id, ct);
        if (group == null)
        {
            return Result<CategoryGroupDto>.Failure("Nhóm không tìm thấy", "NOT_FOUND");
        }

        if (request.Name != null)
            group.Name = request.Name.Trim();
        if (request.Description != null)
            group.Description = request.Description.Trim();
        if (request.IconName != null)
            group.IconName = request.IconName;
        if (request.Color != null)
            group.Color = request.Color;
        if (request.DisplayOrder.HasValue)
            group.DisplayOrder = request.DisplayOrder.Value;

        await _categoryGroupRepository.UpdateAsync(group, ct);

        return Result<CategoryGroupDto>.Success(MapToGroupDto(group));
    }

    public async Task<Result<IEnumerable<CategoryGroupListDto>>> GetAllGroupsAsync(CancellationToken ct = default)
    {
        var groups = await _categoryGroupRepository.GetAllWithCategoriesAsync(ct);
        return Result<IEnumerable<CategoryGroupListDto>>.Success(groups.Select(MapToListDto));
    }

    public async Task<Result<CategoryGroupDto>> GetGroupByIdAsync(int id, CancellationToken ct = default)
    {
        var group = await _categoryGroupRepository.GetByIdAsync(id, ct);
        if (group == null)
        {
            return Result<CategoryGroupDto>.Failure("Nhóm không tìm thấy", "NOT_FOUND");
        }

        return Result<CategoryGroupDto>.Success(MapToGroupDto(group));
    }

    public async Task<Result> DeleteGroupAsync(int id, CancellationToken ct = default)
    {
        var group = await _categoryGroupRepository.GetByIdAsync(id, ct);
        if (group == null)
        {
            return Result.Failure("Nhóm không tìm thấy", "NOT_FOUND");
        }

        if (group.IsSystem)
        {
            return Result.Failure("Không thể xóa nhóm hệ thống", "CANNOT_DELETE_SYSTEM");
        }

        if (group.Categories.Any())
        {
            return Result.Failure("Nhóm có danh mục con, không thể xóa", "HAS_CHILDREN");
        }

        await _categoryGroupRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result<CategoryDto>> CreateCategoryAsync(CreateCategoryRequest request, CancellationToken ct = default)
    {
        var group = await _categoryGroupRepository.GetByIdAsync(request.CategoryGroupId, ct);
        if (group == null)
        {
            return Result<CategoryDto>.Failure("Nhóm không tìm thấy", "NOT_FOUND");
        }

        var category = new Api.Src.Domain.Entities.Category
        {
            CategoryGroupId = request.CategoryGroupId,
            Name = request.Name.Trim(),
            Description = request.Description?.Trim(),
            IconName = request.IconName,
            Color = request.Color,
            DisplayOrder = request.DisplayOrder,
            IsDefault = request.IsDefault,
            IsDebit = request.IsDebit,
            CreationTime = DateTime.UtcNow
        };

        await _categoryRepository.AddAsync(category, ct);

        return Result<CategoryDto>.Success(MapToCategoryDto(category, group.Name));
    }

    public async Task<Result<CategoryDto>> UpdateCategoryAsync(int id, UpdateCategoryRequest request, CancellationToken ct = default)
    {
        var category = await _categoryRepository.GetByIdAsync(id, ct);
        if (category == null)
        {
            return Result<CategoryDto>.Failure("Danh mục không tìm thấy", "NOT_FOUND");
        }

        if (request.Name != null)
            category.Name = request.Name.Trim();
        if (request.Description != null)
            category.Description = request.Description.Trim();
        if (request.IconName != null)
            category.IconName = request.IconName;
        if (request.Color != null)
            category.Color = request.Color;
        if (request.DisplayOrder.HasValue)
            category.DisplayOrder = request.DisplayOrder.Value;
        if (request.IsDefault.HasValue)
            category.IsDefault = request.IsDefault.Value;

        await _categoryRepository.UpdateAsync(category, ct);

        return Result<CategoryDto>.Success(MapToCategoryDto(category, category.CategoryGroup.Name));
    }

    public async Task<Result<IEnumerable<CategoryDto>>> GetAllCategoriesAsync(CancellationToken ct = default)
    {
        var categories = await _categoryRepository.GetAllAsync(ct);
        return Result<IEnumerable<CategoryDto>>.Success(categories.Select(c => MapToCategoryDto(c, c.CategoryGroup.Name)));
    }

    public async Task<Result<IEnumerable<CategoryDto>>> GetCategoriesByGroupIdAsync(int groupId, CancellationToken ct = default)
    {
        var categories = await _categoryRepository.GetByGroupIdAsync(groupId, ct);
        var group = await _categoryGroupRepository.GetByIdAsync(groupId, ct);
        var groupName = group?.Name ?? "";
        return Result<IEnumerable<CategoryDto>>.Success(categories.Select(c => MapToCategoryDto(c, groupName)));
    }

    public async Task<Result<CategoryDto>> GetCategoryByIdAsync(int id, CancellationToken ct = default)
    {
        var category = await _categoryRepository.GetByIdAsync(id, ct);
        if (category == null)
        {
            return Result<CategoryDto>.Failure("Danh mục không tìm thấy", "NOT_FOUND");
        }

        return Result<CategoryDto>.Success(MapToCategoryDto(category, category.CategoryGroup.Name));
    }

    public async Task<Result> DeleteCategoryAsync(int id, CancellationToken ct = default)
    {
        var category = await _categoryRepository.GetByIdAsync(id, ct);
        if (category == null)
        {
            return Result.Failure("Danh mục không tìm thấy", "NOT_FOUND");
        }

        if (await _categoryRepository.HasTransactionsAsync(id, ct))
        {
            return Result.Failure("Danh mục đã có giao dịch, không thể xóa", "HAS_TRANSACTIONS");
        }

        await _categoryRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    private static CategoryGroupDto MapToGroupDto(CategoryGroup group)
    {
        return new CategoryGroupDto
        {
            Id = group.Id,
            Name = group.Name,
            Code = group.Code,
            Type = group.Type,
            Description = group.Description,
            IconName = group.IconName,
            Color = group.Color,
            DisplayOrder = group.DisplayOrder,
            IsSystem = group.IsSystem,
            IsDebit = group.IsDebit,
            CategoryCount = group.Categories?.Count() ?? 0,
            CreationTime = group.CreationTime,
            Categories = group.Categories?.Select(c => MapToCategoryDto(c, group.Name)) ?? Enumerable.Empty<CategoryDto>()
        };
    }

    private static CategoryGroupListDto MapToListDto(CategoryGroup group)
    {
        return new CategoryGroupListDto
        {
            Id = group.Id,
            Name = group.Name,
            Code = group.Code,
            Type = group.Type,
            IconName = group.IconName,
            Color = group.Color,
            DisplayOrder = group.DisplayOrder,
            IsSystem = group.IsSystem,
            CategoryCount = group.Categories?.Count() ?? 0
        };
    }

    private static CategoryDto MapToCategoryDto(Api.Src.Domain.Entities.Category category, string groupName)
    {
        return new CategoryDto
        {
            Id = category.Id,
            CategoryGroupId = category.CategoryGroupId,
            CategoryGroupName = groupName,
            Name = category.Name,
            Description = category.Description,
            IconName = category.IconName,
            Color = category.Color,
            DisplayOrder = category.DisplayOrder,
            IsDefault = category.IsDefault,
            IsDebit = category.IsDebit,
            CreationTime = category.CreationTime
        };
    }
}
