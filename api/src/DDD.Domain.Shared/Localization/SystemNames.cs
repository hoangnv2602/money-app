using DDD.Localization;

namespace DDD.Localization;

/// <summary>
/// Tên tiếng Anh của danh mục, nhóm và gói có sẵn. Cùng nội dung với <c>system_names.dart</c> bên app và
/// <c>systemNames.ts</c> bên web. Server vẫn trả tên tiếng Việt qua API vì client dùng nó làm khoá; bảng này chỉ cho
/// thông báo, email và câu báo lỗi.
/// </summary>
public static class SystemNames
{
    public static readonly IReadOnlyDictionary<string, string> English = new Dictionary<string, string>
    {
        ["Lương"] = "Salary",
        ["Thu nhập khác"] = "Other income",
        ["Thưởng"] = "Bonus",
        ["Ăn sáng"] = "Breakfast",
        ["Ăn uống"] = "Food & drinks",
        ["Con cái"] = "Kids",
        ["Đầu tư"] = "Investments",
        ["Đi chợ"] = "Groceries",
        ["Di chuyển"] = "Transport",
        ["Giải trí"] = "Entertainment",
        ["Giáo dục"] = "Education",
        ["Hoá đơn & Tiện ích"] = "Bills & utilities",
        ["Mua sắm"] = "Shopping",
        ["Nhà cửa"] = "Housing",
        ["Sức khoẻ"] = "Health",
        ["Đi vay"] = "Borrowed",
        ["Thu nợ"] = "Debt collected",
        ["Vay mượn"] = "Borrowing",
        ["Cho vay"] = "Lent",
        ["Trả nợ"] = "Debt repaid",
        [Lang.Pick("Thu nhập", "Income")] = "Income",
        ["Chi tiêu thiết yếu"] = "Essentials",
        ["Chi tiêu cá nhân"] = "Personal",
        [Lang.Pick("Vay/Nợ", "Debt")] = "Debts & loans",
        ["Premium tháng"] = "Premium monthly",
        ["Premium năm"] = "Premium yearly",
        ["Liên kết ngân hàng"] = "Bank linking",
        ["Không giới hạn ví và ngân sách"] = "Unlimited wallets and budgets",
        ["Tiết kiệm 2 tháng so với gói tháng"] = "Two months free compared with monthly",
        ["Mở khoá liên kết tài khoản ngân hàng vào ví"] = "Link bank accounts to your wallets",
    };
}
