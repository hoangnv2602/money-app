using DDD.Categories;
using DDD.Localization;
using DDD.Transactions;
using Microsoft.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Seeders;

/// <summary>
/// Danh mục dùng chung cho mọi người dùng. Chỉ thêm cái còn thiếu theo id, kể cả cái quản trị đã xoá cũng không thêm lại:
/// quản trị sửa danh sách này ở trang quản trị, chạy lại khi triển khai không được ghi đè.
///
/// Tên là khoá để ghi nhanh, nhập file và dịch: thêm ở đây thì thêm cả <see cref="SystemNames"/> và hai bảng bên client.
/// </summary>
public class CategorySeeder
{
    public static readonly Guid EssentialGroupId = new("d0000000-0000-0000-0000-0000000000b1");
    public static readonly Guid LifestyleGroupId = new("d0000000-0000-0000-0000-0000000000b2");
    public static readonly Guid IncomeGroupId = new("d0000000-0000-0000-0000-0000000000b3");
    public static readonly Guid DebtGroupId = new("d0000000-0000-0000-0000-0000000000b4");

    public record Default(
        Guid Id, string Name, string Icon, string Color, Guid GroupId, TransactionType Type, int SortOrder, string? Parent = null);

    /// <summary>Cha đứng trước con.</summary>
    public static readonly IReadOnlyList<Default> Defaults =
    [
        new(new("d0000000-0000-0000-0000-0000000000c1"), "Ăn uống", "restaurant", "#F97316", EssentialGroupId, TransactionType.Expense, 1),
        new(new("d0000000-0000-0000-0000-0000000000c2"), "Nhà cửa", "home", "#EF4444", EssentialGroupId, TransactionType.Expense, 2),
        new(new("d0000000-0000-0000-0000-0000000000c3"), "Di chuyển", "directions_car", "#0EA5E9", EssentialGroupId, TransactionType.Expense, 3),
        new(new("d0000000-0000-0000-0000-0000000000c4"), "Mua sắm", "shopping_bag", "#8B5CF6", LifestyleGroupId, TransactionType.Expense, 4),
        new(new("d0000000-0000-0000-0000-0000000000c5"), "Lương", "work", "#22C55E", IncomeGroupId, TransactionType.Income, 5),
        new(new("d0000000-0000-0000-0000-0000000000c6"), "Thưởng", "star", "#14B8A6", IncomeGroupId, TransactionType.Income, 6),
        new(new("d0000000-0000-0000-0000-0000000000c7"), "Vay mượn", "handshake", "#F59E0B", LifestyleGroupId, TransactionType.Debt, 7),
        new(new("d0000000-0000-0000-0000-0000000000c9"), "Hoá đơn & Tiện ích", "receipt", "#64748B", EssentialGroupId, TransactionType.Expense, 8),
        new(new("d0000000-0000-0000-0000-0000000000ca"), "Sức khoẻ", "local_hospital", "#10B981", EssentialGroupId, TransactionType.Expense, 9),
        new(new("d0000000-0000-0000-0000-0000000000cb"), "Giải trí", "movie", "#EC4899", LifestyleGroupId, TransactionType.Expense, 10),
        new(new("d0000000-0000-0000-0000-0000000000cc"), "Con cái", "child_care", "#F472B6", EssentialGroupId, TransactionType.Expense, 11),
        new(new("d0000000-0000-0000-0000-0000000000cd"), "Giáo dục", "school", "#6366F1", LifestyleGroupId, TransactionType.Expense, 12),
        new(new("d0000000-0000-0000-0000-0000000000ce"), "Đầu tư", "trending_up", "#0891B2", LifestyleGroupId, TransactionType.Expense, 13),
        new(new("d0000000-0000-0000-0000-0000000000cf"), "Thu nhập khác", "payments", "#84CC16", IncomeGroupId, TransactionType.Income, 14),
        new(new("d0000000-0000-0000-0000-0000000000da"), "Ăn sáng", "free_breakfast", "#FB923C", EssentialGroupId, TransactionType.Expense, 15, "Ăn uống"),
        new(new("d0000000-0000-0000-0000-0000000000db"), "Đi chợ", "shopping_cart", "#FDBA74", EssentialGroupId, TransactionType.Expense, 16, "Ăn uống"),
        new(new("d0000000-0000-0000-0000-0000000000dc"), "Đi vay", "borrow", "#F59E0B", DebtGroupId, TransactionType.Debt, 17),
        new(new("d0000000-0000-0000-0000-0000000000df"), "Thu nợ", "collect", "#FBBF24", DebtGroupId, TransactionType.Debt, 18),
        new(new("d0000000-0000-0000-0000-0000000000dd"), "Trả nợ", "repay", "#EF4444", DebtGroupId, TransactionType.DebtOut, 19),
        new(new("d0000000-0000-0000-0000-0000000000de"), "Cho vay", "lend", "#F97316", DebtGroupId, TransactionType.DebtOut, 20),
        new(new("d0000000-0000-0000-0000-000000000101"), "Ăn trưa", "noodles", "#FFBE45", EssentialGroupId, TransactionType.Expense, 21, "Ăn uống"),
        new(new("d0000000-0000-0000-0000-000000000102"), "Ăn tối", "hotpot", "#8CC152", EssentialGroupId, TransactionType.Expense, 22, "Ăn uống"),
        new(new("d0000000-0000-0000-0000-000000000103"), "Cà phê", "coffee", "#B07B5B", EssentialGroupId, TransactionType.Expense, 23, "Ăn uống"),
        new(new("d0000000-0000-0000-0000-000000000104"), "Nhà hàng", "cloche", "#9A7AF2", EssentialGroupId, TransactionType.Expense, 24, "Ăn uống"),
        new(new("d0000000-0000-0000-0000-000000000105"), "Hoá đơn điện", "bolt", "#3F4D70", EssentialGroupId, TransactionType.Expense, 25, "Hoá đơn & Tiện ích"),
        new(new("d0000000-0000-0000-0000-000000000106"), "Hoá đơn nước", "water_drop", "#4C7DF0", EssentialGroupId, TransactionType.Expense, 26, "Hoá đơn & Tiện ích"),
        new(new("d0000000-0000-0000-0000-000000000107"), "Hoá đơn điện thoại", "phone_call", "#2FB5B5", EssentialGroupId, TransactionType.Expense, 27, "Hoá đơn & Tiện ích"),
        new(new("d0000000-0000-0000-0000-000000000108"), "Hoá đơn internet", "wifi", "#6366F1", EssentialGroupId, TransactionType.Expense, 28, "Hoá đơn & Tiện ích"),
        new(new("d0000000-0000-0000-0000-000000000109"), "Hoá đơn gas", "gas", "#3F4D70", EssentialGroupId, TransactionType.Expense, 29, "Hoá đơn & Tiện ích"),
        new(new("d0000000-0000-0000-0000-00000000010a"), "Hoá đơn TV", "tv", "#9A7AF2", EssentialGroupId, TransactionType.Expense, 30, "Hoá đơn & Tiện ích"),
        new(new("d0000000-0000-0000-0000-00000000010b"), "Thuê nhà", "key", "#4C7DF0", EssentialGroupId, TransactionType.Expense, 31, "Hoá đơn & Tiện ích"),
        new(new("d0000000-0000-0000-0000-00000000010c"), "Trả góp", "credit_card", "#6366F1", EssentialGroupId, TransactionType.Expense, 32, "Hoá đơn & Tiện ích"),
        new(new("d0000000-0000-0000-0000-00000000010d"), "Xăng dầu", "local_gas_station", "#F26D6D", EssentialGroupId, TransactionType.Expense, 33, "Di chuyển"),
        new(new("d0000000-0000-0000-0000-00000000010e"), "Gửi xe", "local_parking", "#4C7DF0", EssentialGroupId, TransactionType.Expense, 34, "Di chuyển"),
        new(new("d0000000-0000-0000-0000-00000000010f"), "Bảo dưỡng xe", "build", "#F5935A", EssentialGroupId, TransactionType.Expense, 35, "Di chuyển"),
        new(new("d0000000-0000-0000-0000-000000000110"), "Taxi", "local_taxi", "#3F4D70", EssentialGroupId, TransactionType.Expense, 36, "Di chuyển"),
        new(new("d0000000-0000-0000-0000-000000000111"), "Mua xe", "motorbike", "#FFBE45", EssentialGroupId, TransactionType.Expense, 37, "Di chuyển"),
        new(new("d0000000-0000-0000-0000-000000000112"), "Quần áo", "checkroom", "#4BAFF0", LifestyleGroupId, TransactionType.Expense, 38, "Mua sắm"),
        new(new("d0000000-0000-0000-0000-000000000113"), "Giày dép", "shoes", "#2FB5B5", LifestyleGroupId, TransactionType.Expense, 39, "Mua sắm"),
        new(new("d0000000-0000-0000-0000-000000000114"), "Phụ kiện", "watch", "#3F4D70", LifestyleGroupId, TransactionType.Expense, 40, "Mua sắm"),
        new(new("d0000000-0000-0000-0000-000000000115"), "Làm đẹp", "cosmetics", "#F283B6", LifestyleGroupId, TransactionType.Expense, 41, "Mua sắm"),
        new(new("d0000000-0000-0000-0000-000000000116"), "Đồ dùng cá nhân", "umbrella", "#1EA7C9", LifestyleGroupId, TransactionType.Expense, 42, "Mua sắm"),
        new(new("d0000000-0000-0000-0000-000000000117"), "Đồ gia dụng", "laundry", "#2FB5B5", LifestyleGroupId, TransactionType.Expense, 43, "Mua sắm"),
        new(new("d0000000-0000-0000-0000-000000000118"), "Mua sắm đồ đạc", "weekend", "#FFBE45", LifestyleGroupId, TransactionType.Expense, 44, "Mua sắm"),
        new(new("d0000000-0000-0000-0000-000000000119"), "Thiết bị điện tử", "computer", "#2FB5B5", LifestyleGroupId, TransactionType.Expense, 45, "Mua sắm"),
        new(new("d0000000-0000-0000-0000-00000000011a"), "Khám chữa bệnh", "stethoscope", "#4C7DF0", EssentialGroupId, TransactionType.Expense, 46, "Sức khoẻ"),
        new(new("d0000000-0000-0000-0000-00000000011b"), "Thuốc", "pill", "#6366F1", EssentialGroupId, TransactionType.Expense, 47, "Sức khoẻ"),
        new(new("d0000000-0000-0000-0000-00000000011c"), "Chăm sóc cá nhân", "spa", "#3DBE8B", EssentialGroupId, TransactionType.Expense, 48, "Sức khoẻ"),
        new(new("d0000000-0000-0000-0000-00000000011d"), "Thể thao", "sports_ball", "#2FB5B5", EssentialGroupId, TransactionType.Expense, 49, "Sức khoẻ"),
        new(new("d0000000-0000-0000-0000-00000000011e"), "Phim ảnh", "popcorn", "#4BAFF0", LifestyleGroupId, TransactionType.Expense, 50, "Giải trí"),
        new(new("d0000000-0000-0000-0000-00000000011f"), "Trò chơi", "sports_esports", "#9A7AF2", LifestyleGroupId, TransactionType.Expense, 51, "Giải trí"),
        new(new("d0000000-0000-0000-0000-000000000120"), "Du lịch", "flight", "#4BAFF0", LifestyleGroupId, TransactionType.Expense, 52, "Giải trí"),
        new(new("d0000000-0000-0000-0000-000000000121"), "Tiệc tùng", "drinks", "#4C7DF0", LifestyleGroupId, TransactionType.Expense, 53, "Giải trí"),
        new(new("d0000000-0000-0000-0000-000000000122"), "Bạn bè & Người yêu", "favorite", "#9A7AF2", LifestyleGroupId, TransactionType.Expense, 54, "Giải trí"),
        new(new("d0000000-0000-0000-0000-000000000123"), "Giao lưu, quan hệ", "groups", "#6366F1", LifestyleGroupId, TransactionType.Expense, 55, "Giải trí"),
        new(new("d0000000-0000-0000-0000-000000000124"), "Sách", "menu_book", "#3F4D70", LifestyleGroupId, TransactionType.Expense, 56, "Giáo dục"),
        new(new("d0000000-0000-0000-0000-000000000125"), "Học phí", "pencil", "#6366F1", LifestyleGroupId, TransactionType.Expense, 57, "Giáo dục"),
        new(new("d0000000-0000-0000-0000-000000000126"), "Gia đình", "family", "#FFBE45", EssentialGroupId, TransactionType.Expense, 58),
        new(new("d0000000-0000-0000-0000-000000000127"), "Dịch vụ gia đình", "cleaning", "#4BAFF0", EssentialGroupId, TransactionType.Expense, 59, "Gia đình"),
        new(new("d0000000-0000-0000-0000-000000000128"), "Sửa chữa nhà cửa", "paint_roller", "#FFBE45", EssentialGroupId, TransactionType.Expense, 60, "Gia đình"),
        new(new("d0000000-0000-0000-0000-000000000129"), "Vật nuôi", "pets", "#F5935A", EssentialGroupId, TransactionType.Expense, 61, "Gia đình"),
        new(new("d0000000-0000-0000-0000-00000000012a"), "Về quê", "bus", "#3DBE8B", EssentialGroupId, TransactionType.Expense, 62, "Gia đình"),
        new(new("d0000000-0000-0000-0000-00000000012b"), "Quà tặng & Quyên góp", "card_giftcard", "#F26D6D", LifestyleGroupId, TransactionType.Expense, 63),
        new(new("d0000000-0000-0000-0000-00000000012c"), "Biếu tặng", "gift_bag", "#FFBE45", LifestyleGroupId, TransactionType.Expense, 64, "Quà tặng & Quyên góp"),
        new(new("d0000000-0000-0000-0000-00000000012d"), "Từ thiện", "volunteer_activism", "#F26D6D", LifestyleGroupId, TransactionType.Expense, 65, "Quà tặng & Quyên góp"),
        new(new("d0000000-0000-0000-0000-00000000012e"), "Hiếu hỉ", "flowers", "#8CC152", LifestyleGroupId, TransactionType.Expense, 66),
        new(new("d0000000-0000-0000-0000-00000000012f"), "Cưới hỏi", "rings", "#F283B6", LifestyleGroupId, TransactionType.Expense, 67, "Hiếu hỉ"),
        new(new("d0000000-0000-0000-0000-000000000130"), "Tang lễ", "church", "#6B7A94", LifestyleGroupId, TransactionType.Expense, 68, "Hiếu hỉ"),
        new(new("d0000000-0000-0000-0000-000000000131"), "Nội ngoại", "grandparents", "#3DBE8B", LifestyleGroupId, TransactionType.Expense, 69, "Hiếu hỉ"),
        new(new("d0000000-0000-0000-0000-000000000132"), "Thăm hỏi", "fruit", "#3DBE8B", LifestyleGroupId, TransactionType.Expense, 70, "Hiếu hỉ"),
        new(new("d0000000-0000-0000-0000-000000000133"), "Tết", "celebration", "#6366F1", LifestyleGroupId, TransactionType.Expense, 71),
        new(new("d0000000-0000-0000-0000-000000000134"), "Bảo hiểm", "insurance", "#4BAFF0", EssentialGroupId, TransactionType.Expense, 72),
        new(new("d0000000-0000-0000-0000-000000000135"), "Kinh doanh", "store", "#3F4D70", LifestyleGroupId, TransactionType.Expense, 73),
        new(new("d0000000-0000-0000-0000-000000000136"), "Công ty", "office", "#6B7A94", LifestyleGroupId, TransactionType.Expense, 74),
        new(new("d0000000-0000-0000-0000-000000000137"), "Chi phí", "tax", "#6B7A94", EssentialGroupId, TransactionType.Expense, 75),
        new(new("d0000000-0000-0000-0000-000000000138"), "Rút tiền", "atm", "#3DBE8B", EssentialGroupId, TransactionType.Expense, 76),
        new(new("d0000000-0000-0000-0000-000000000139"), "Các chi phí khác", "package", "#6B7A94", EssentialGroupId, TransactionType.Expense, 99),
        new(new("d0000000-0000-0000-0000-00000000013a"), "Thu lãi", "coins", "#4C7DF0", IncomeGroupId, TransactionType.Income, 78, "Thu nhập khác"),
        new(new("d0000000-0000-0000-0000-00000000013b"), "Được tặng", "red_envelope", "#FFBE45", IncomeGroupId, TransactionType.Income, 79, "Thu nhập khác"),
        new(new("d0000000-0000-0000-0000-00000000013c"), "Bán đồ", "sell", "#3DBE8B", IncomeGroupId, TransactionType.Income, 80, "Thu nhập khác"),
        new(new("d0000000-0000-0000-0000-00000000013d"), "Đầu tư tài chính", "gold", "#9A7AF2", IncomeGroupId, TransactionType.Income, 81),
    ];

    private readonly AppDbContext _context;

    public CategorySeeder(AppDbContext context)
    {
        _context = context;
    }

    public async Task<int> SeedAsync(CancellationToken cancellationToken = default)
    {
        var now = DateTime.UtcNow;
        var groups = new[]
        {
            new CategoryGroup { Id = EssentialGroupId, Name = "Chi tiêu thiết yếu", Icon = "home", Color = "#EF4444", SortOrder = 1, CreatedAt = now },
            new CategoryGroup { Id = LifestyleGroupId, Name = "Chi tiêu cá nhân", Icon = "shopping_bag", Color = "#8B5CF6", SortOrder = 2, CreatedAt = now },
            new CategoryGroup { Id = IncomeGroupId, Name = "Thu nhập", Icon = "work", Color = "#22C55E", SortOrder = 3, CreatedAt = now },
            new CategoryGroup { Id = DebtGroupId, Name = "Vay/Nợ", Icon = "handshake", Color = "#F59E0B", SortOrder = 4, CreatedAt = now }
        };
        var knownGroups = await _context.CategoryGroups.Select(g => g.Id).ToListAsync(cancellationToken);
        _context.CategoryGroups.AddRange(groups.Where(g => !knownGroups.Contains(g.Id)));

        var known = await _context.Categories.IgnoreQueryFilters()
            .Where(c => c.CustomerId == null)
            .ToDictionaryAsync(c => c.Id, cancellationToken);
        var idOf = Defaults.ToDictionary(d => d.Name, d => d.Id);
        var added = new List<Category>();
        foreach (var item in Defaults.Where(d => !known.ContainsKey(d.Id)))
        {
            var parent = item.Parent == null ? null : known[idOf[item.Parent]];
            var category = new Category
            {
                Id = item.Id,
                Name = item.Name,
                Icon = item.Icon,
                Color = item.Color,
                // Quản trị có thể đã chuyển nhóm, xoá hoặc đặt cha cho danh mục cha; con phải cùng nhóm và chỉ có hai cấp.
                CategoryGroupId = parent?.CategoryGroupId ?? item.GroupId,
                ParentCategoryId = parent is { DeletedAt: null, ParentCategoryId: null } ? parent.Id : null,
                TransactionType = item.Type,
                SortOrder = item.SortOrder,
                CreatedAt = now
            };
            known[category.Id] = category;
            added.Add(category);
        }

        _context.Categories.AddRange(added);
        await _context.SaveChangesAsync(cancellationToken);
        await MergeOwnDuplicatesAsync(added, now, cancellationToken);
        return added.Count;
    }

    /// <summary>
    /// Ai đã tự tạo danh mục cùng tên, cùng loại thì nhập vào danh mục chung vừa thêm, không thì ô chọn danh mục hiện hai
    /// dòng giống hệt nhau. Chỉ làm với danh mục vừa thêm: người dùng đặt trùng tên về sau là ý của họ.
    /// </summary>
    private async Task MergeOwnDuplicatesAsync(List<Category> added, DateTime now, CancellationToken cancellationToken)
    {
        if (added.Count == 0) return;

        var targets = new Dictionary<(string, TransactionType), Category>();
        foreach (var category in added)
        {
            targets[(Key(category.Name), category.TransactionType)] = category;
            if (SystemNames.English.TryGetValue(category.Name, out var english))
                targets.TryAdd((Key(english), category.TransactionType), category);
        }

        var own = await _context.Categories.AsNoTracking().Where(c => c.CustomerId != null).ToListAsync(cancellationToken);
        var repository = new CategoryRepository(_context);
        foreach (var source in own)
        {
            if (!targets.TryGetValue((Key(source.Name), source.TransactionType), out var target)) continue;

            // Chỉ có hai cấp: danh mục chung là con thì các con của danh mục cũ lên làm con của cha nó.
            if (target.ParentCategoryId is { } grandparent)
                await _context.Categories.Where(c => c.ParentCategoryId == source.Id)
                    .ExecuteUpdateAsync(set => set
                        .SetProperty(c => c.ParentCategoryId, grandparent)
                        .SetProperty(c => c.CategoryGroupId, target.CategoryGroupId)
                        .SetProperty(c => c.UpdatedAt, now), cancellationToken);

            await repository.MergeAsync(source, target);
        }
    }

    private static string Key(string name) => name.Trim().ToLowerInvariant();
}
