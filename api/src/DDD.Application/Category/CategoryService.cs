using DDD.Application.Common;
using DDD.Application.Contracts.Category;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using CategoryEntity = DDD.Domain.Entities.Category;

namespace DDD.Application.Category;

/// <summary>
/// Danh mục có hai loại: danh mục hệ thống (CustomerId null) do admin quản lý và dùng
/// chung cho mọi người, và danh mục riêng do từng người dùng tự tạo. Người dùng chỉ
/// đọc/sửa/xoá được danh mục riêng của mình.
/// </summary>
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

    /// <summary>
    /// Nhóm danh mục nạp kèm toàn bộ danh mục con, trong đó có danh mục riêng của người
    /// khác. Lọc lại theo người gọi trước khi trả ra ngoài.
    /// </summary>
    private IEnumerable<CategoryEntity> VisibleOnly(IEnumerable<CategoryEntity>? categories)
    {
        if (categories == null) return [];

        var scope = _guard.CustomerScope;
        return scope == null
            ? categories
            : categories.Where(c => c.CustomerId == null || c.CustomerId == scope);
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

    // Nhóm danh mục là bộ khung phân loại chung, chỉ admin được đụng vào.
    public async Task<CategoryGroupDto> CreateCategoryGroupAsync(CreateCategoryGroupRequest request)
    {
        _guard.EnsureAdmin();

        var group = new CategoryGroup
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
        if (group == null) throw new KeyNotFoundException("Category group not found");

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
        var categories = await _categoryRepository.GetVisibleAsync(_guard.CustomerScope);
        return categories.Select(MapCategoryToDto).ToList();
    }

    public async Task<CategoryDto?> GetCategoryByIdAsync(Guid id)
    {
        var category = await _categoryRepository.GetByIdAsync(id);
        if (category == null) return null;

        if (!CanRead(category)) return null;

        return MapCategoryToDto(category);
    }

    public async Task<List<CategoryDto>> GetCategoriesByGroupIdAsync(Guid groupId)
    {
        var categories = await _categoryRepository.GetByGroupIdAsync(groupId, _guard.CustomerScope);
        return categories.Select(MapCategoryToDto).ToList();
    }

    public async Task<CategoryDto> CreateCategoryAsync(CreateCategoryRequest request)
    {
        if (!Enum.IsDefined(typeof(TransactionType), request.TransactionType))
            throw new ArgumentException($"Loại giao dịch không hợp lệ: {request.TransactionType}.");

        var type = (TransactionType)request.TransactionType;
        if (!type.IsUserSelectable())
            throw new ArgumentException("Danh mục chỉ dùng cho thu nhập, chi tiêu hoặc vay/nợ.");

        // Admin tạo danh mục hệ thống (CustomerId null); customer tạo danh mục riêng.
        var ownerId = _guard.IsAdmin ? (Guid?)null : _guard.RequireCustomerId();

        var category = new CategoryEntity
        {
            CustomerId = ownerId,
            Name = request.Name,
            Color = request.Color,
            Icon = request.Icon,
            CategoryGroupId = request.CategoryGroupId,
            TransactionType = type,
            SortOrder = request.SortOrder,
            IsActive = true
        };

        await _categoryRepository.AddAsync(category);
        return MapCategoryToDto(category);
    }

    public async Task<CategoryDto> UpdateCategoryAsync(Guid id, UpdateCategoryRequest request)
    {
        var category = await _categoryRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Category not found");

        EnsureCanModify(category);

        if (request.Name != null) category.Name = request.Name;
        if (request.Color != null) category.Color = request.Color;
        if (request.Icon != null) category.Icon = request.Icon;
        if (request.SortOrder.HasValue) category.SortOrder = request.SortOrder;
        if (request.IsActive.HasValue) category.IsActive = request.IsActive.Value;

        category.UpdatedAt = DateTime.UtcNow;

        await _categoryRepository.UpdateAsync(category);
        return MapCategoryToDto(category);
    }

    public async Task DeleteCategoryAsync(Guid id)
    {
        var category = await _categoryRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException("Category not found");

        EnsureCanModify(category);

        // Xoá danh mục đang được tham chiếu sẽ làm hỏng lịch sử giao dịch; ẩn đi là đủ.
        if (await _categoryRepository.IsInUseAsync(id))
            throw new InvalidOperationException(
                "Danh mục đang được dùng ở giao dịch nên không xoá được. Hãy tắt (IsActive = false) thay vì xoá.");

        await _categoryRepository.DeleteAsync(id);
    }

    private bool CanRead(CategoryEntity category)
        => category.IsSystem || category.CustomerId == _guard.CustomerScope || _guard.IsAdmin;

    /// <summary>Danh mục hệ thống chỉ admin sửa được; danh mục riêng chỉ chủ của nó sửa được.</summary>
    private void EnsureCanModify(CategoryEntity category)
    {
        if (category.IsSystem)
        {
            _guard.EnsureAdmin();
            return;
        }

        _guard.EnsureCustomer(category.CustomerId!.Value);
    }

    private CategoryGroupDto MapGroupToDto(CategoryGroup group)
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
            Categories = VisibleOnly(group.Categories).Select(MapCategoryToDto).ToList()
        };
    }

    private static CategoryDto MapCategoryToDto(CategoryEntity category)
    {
        return new CategoryDto
        {
            Id = category.Id,
            CustomerId = category.CustomerId,
            IsSystem = category.IsSystem,
            Name = category.Name,
            CategoryGroupName = category.CategoryGroup?.Name,
            Color = category.Color,
            Icon = category.Icon,
            CategoryGroupId = category.CategoryGroupId,
            TransactionType = (int)category.TransactionType,
            IsActive = category.IsActive,
            SortOrder = category.SortOrder
        };
    }
}
