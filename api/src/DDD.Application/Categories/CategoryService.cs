using DDD.AdminUsers;
using DDD.Common;
using DDD.Localization;
using DDD.Subscriptions;
using DDD.Transactions;

namespace DDD.Categories;

/// <summary>
/// Danh mục có hai loại: danh mục hệ thống (CustomerId null) do admin quản lý và dùng
/// chung cho mọi người, và danh mục riêng do từng người dùng tự tạo. Người dùng chỉ
/// đọc/sửa/xoá được danh mục riêng của mình.
/// </summary>
public class CategoryService : ICategoryService
{
    private readonly ICategoryGroupRepository _categoryGroupRepository;
    private readonly ICategoryRepository _categoryRepository;

    private readonly IPlanLimitService _planLimits;
    private readonly ResourceGuard _guard;

    public CategoryService(
        ICategoryGroupRepository categoryGroupRepository,
        ICategoryRepository categoryRepository,
        IPlanLimitService planLimits,
        ResourceGuard guard)
    {
        _categoryGroupRepository = categoryGroupRepository;
        _categoryRepository = categoryRepository;
        _planLimits = planLimits;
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
    private IEnumerable<Category> VisibleOnly(IEnumerable<Category>? categories)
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
        if (group == null) throw new KeyNotFoundException(Lang.Pick(
            "Không tìm thấy nhóm danh mục.",
            "Category group not found."));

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
        if (request.Id is { } id && await _categoryRepository.GetByIdAsync(id) is { } existing)
        {
            EnsureCanModify(existing);
            return MapCategoryToDto(existing);
        }

        if (!Enum.IsDefined(typeof(TransactionType), request.TransactionType))
            throw new ArgumentException(Lang.Pick(
                $"Loại giao dịch không hợp lệ: {request.TransactionType}.",
                $"Invalid transaction type: {request.TransactionType}."));

        var type = (TransactionType)request.TransactionType;
        if (!type.IsUserSelectable())
            throw new ArgumentException(Lang.Pick(
                "Danh mục chỉ dùng cho thu nhập, chi tiêu hoặc vay/nợ.",
                "Categories can only be used for income, expense or debt."));

        var name = RequireName(request.Name);

        await ValidateParentAsync(request.ParentCategoryId, request.CategoryGroupId, type);

        // Admin tạo danh mục hệ thống (CustomerId null); customer tạo danh mục riêng.
        var ownerId = _guard.IsAdmin ? (Guid?)null : _guard.RequireCustomerId();

        if (ownerId is { } customerId && type == TransactionType.Expense)
            await _planLimits.EnsureCanAddExpenseCategoryAsync(customerId);

        var category = new Category
        {
            Id = request.Id ?? Guid.NewGuid(),
            CustomerId = ownerId,
            Name = name,
            Color = request.Color,
            Icon = request.Icon,
            CategoryGroupId = request.CategoryGroupId,
            // App gộp lần tạo và lần sửa khi mất mạng, nên "bỏ cha" có thể tới ngay trong lệnh tạo.
            ParentCategoryId = request.ParentCategoryId == Guid.Empty ? null : request.ParentCategoryId,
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
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy danh mục.", "Category not found."));

        EnsureCanModify(category);

        if (request.ParentCategoryId.HasValue)
        {
            if (request.ParentCategoryId.Value == Guid.Empty)
            {
                category.ParentCategoryId = null;
            }
            else
            {
                // Đang có con mà lại gán cho nó một cha thì con của nó thành cấp 3 —
                // vượt quá 2 cấp cho phép.
                if (await _categoryRepository.HasChildrenAsync(category.Id))
                    throw new ArgumentException(
                        Lang.Pick(
                            "Danh mục này đang có danh mục con nên không thể trở thành danh mục con của nơi khác.",
                            "This category has subcategories, so it can't become a subcategory itself."));

                await ValidateParentAsync(
                    request.ParentCategoryId, category.CategoryGroupId, category.TransactionType,
                    excludeCategoryId: category.Id);
                category.ParentCategoryId = request.ParentCategoryId;
            }
        }

        if (request.Name != null) category.Name = RequireName(request.Name);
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
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy danh mục.", "Category not found."));

        EnsureCanModify(category);

        // Xoá danh mục đang được tham chiếu sẽ làm hỏng lịch sử giao dịch; ẩn đi là đủ.
        if (await _categoryRepository.IsInUseAsync(id))
            throw new InvalidOperationException(
                Lang.Pick(
                    "Danh mục đang được dùng nên không xoá được. Bạn có thể ẩn danh mục này thay vì xoá.",
                    "This category is in use and can't be deleted. You can hide it instead."));

        // Xoá danh mục cha mà còn con thì các con thành mồ côi, hiện lẫn vào cấp cao nhất
        // ngoài ý muốn — bắt xử lý con trước.
        if (await _categoryRepository.HasChildrenAsync(id))
            throw new InvalidOperationException(
                Lang.Pick(
                    "Danh mục đang có danh mục con nên không xoá được. Hãy xoá hoặc chuyển các danh mục con trước.",
                    "This category has subcategories and can't be deleted. Delete or move them first."));

        await _categoryRepository.DeleteAsync(id);
    }

    public Task<IReadOnlyDictionary<Guid, int>> GetMyUsageAsync() =>
        _categoryRepository.GetUsageAsync(_guard.RequireCustomerId());

    public async Task<CategoryDto> MergeCategoryAsync(Guid id, MergeCategoryRequest request)
    {
        var source = await _categoryRepository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick(
                "Không tìm thấy danh mục cần gộp.",
                "The category to merge was not found."));

        EnsureCanModify(source);

        if (request.TargetCategoryId == id)
            throw new ArgumentException(Lang.Pick(
                "Hãy chọn một danh mục khác để gộp vào.",
                "Please choose a different category to merge into."));

        var target = await _categoryRepository.GetByIdAsync(request.TargetCategoryId);
        if (target == null || !CanRead(target))
            throw new ArgumentException(Lang.Pick(
                "Không tìm thấy danh mục để gộp vào.",
                "The category to merge into was not found."));

        // Danh mục hệ thống là của mọi người, gộp vào danh mục riêng thì giao dịch của người
        // khác trỏ sang một danh mục họ không thấy.
        if (source.IsSystem && !target.IsSystem)
            throw new ArgumentException(Lang.Pick(
                "Danh mục hệ thống chỉ gộp được vào danh mục hệ thống khác.",
                "Built-in categories can only be merged into other built-in categories."));

        if (target.TransactionType != source.TransactionType)
            throw new ArgumentException(Lang.Pick(
                "Chỉ gộp được hai danh mục cùng loại thu/chi.",
                "Only categories of the same type can be merged."));

        if (target.ParentCategoryId != null && await _categoryRepository.HasChildrenAsync(id))
            throw new ArgumentException(
                Lang.Pick(
                    "Danh mục này có danh mục con nên chỉ gộp được vào danh mục cấp cao nhất.",
                    "This category has subcategories, so it can only be merged into a top-level category."));

        await _categoryRepository.MergeAsync(source, target);
        return MapCategoryToDto(target);
    }

    /// <summary>
    /// Kiểm danh mục cha hợp lệ: tồn tại, người gọi thấy được, cùng nhóm, cùng loại
    /// thu/chi, và bản thân nó chưa có cha (tối đa 2 cấp).
    /// </summary>
    private async Task ValidateParentAsync(
        Guid? parentCategoryId, Guid categoryGroupId, TransactionType type, Guid? excludeCategoryId = null)
    {
        if (parentCategoryId is not { } parentId || parentId == Guid.Empty) return;

        if (parentId == excludeCategoryId)
            throw new ArgumentException(Lang.Pick(
                "Danh mục không thể là cha của chính nó.",
                "A category can't be its own parent."));

        var parent = await _categoryRepository.GetByIdAsync(parentId);
        if (parent == null || !CanRead(parent))
            throw new ArgumentException(Lang.Pick("Không tìm thấy danh mục cha.", "Parent category not found."));

        if (parent.ParentCategoryId != null)
            throw new ArgumentException(
                Lang.Pick(
                    "Danh mục cha đã là danh mục con của một danh mục khác, chỉ lồng được tối đa 2 cấp.",
                    "The parent category is already a subcategory. Only 2 levels are allowed."));

        if (parent.CategoryGroupId != categoryGroupId)
            throw new ArgumentException(Lang.Pick(
                "Danh mục con phải cùng nhóm với danh mục cha.",
                "A subcategory must be in the same group as its parent."));

        if (parent.TransactionType != type)
            throw new ArgumentException(Lang.Pick(
                "Danh mục con phải cùng loại thu/chi với danh mục cha.",
                "A subcategory must be the same type as its parent."));
    }

    private static string RequireName(string? name)
    {
        var trimmed = name?.Trim();
        if (string.IsNullOrEmpty(trimmed)) throw new ArgumentException(Lang.Pick(
            "Tên danh mục không được để trống.",
            "Category name can't be empty."));
        if (trimmed.Length > 100) throw new ArgumentException(Lang.Pick(
            "Tên danh mục tối đa 100 ký tự.",
            "Category name can't be longer than 100 characters."));
        return trimmed;
    }

    private bool CanRead(Category category)
        => category.IsSystem || category.CustomerId == _guard.CustomerScope || _guard.IsAdmin;

    /// <summary>Danh mục hệ thống chỉ admin sửa được; danh mục riêng chỉ chủ của nó sửa được.</summary>
    private void EnsureCanModify(Category category)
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

    private static CategoryDto MapCategoryToDto(Category category)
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
            ParentCategoryId = category.ParentCategoryId,
            ParentCategoryName = category.ParentCategory?.Name,
            TransactionType = (int)category.TransactionType,
            IsActive = category.IsActive,
            SortOrder = category.SortOrder
        };
    }
}
