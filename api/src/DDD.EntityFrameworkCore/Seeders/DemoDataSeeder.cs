using DDD.Payments;
using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.Customers;
using DDD.EntityFrameworkCore;
using DDD.RecurringRules;
using DDD.Reminders;
using DDD.Subscriptions;
using DDD.Transactions;
using DDD.Wallets;
using Microsoft.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Seeders;

/// <summary>
/// Dựng một bộ dữ liệu mẫu đầy đủ quanh đúng một khách hàng, để chạy thử app mobile và
/// web admin mà không phải nhập tay.
///
/// Chạy lại được nhiều lần: mỗi lần sẽ xoá sạch dữ liệu của khách hàng mẫu rồi tạo lại,
/// nên số liệu luôn bám theo tháng hiện tại. Id cố định để dễ tra khi gỡ lỗi.
/// Chỉ đụng vào dữ liệu mang <see cref="DemoCustomerEmail"/> — dữ liệu thật không bị ảnh hưởng.
/// </summary>
public class DemoDataSeeder
{
    public const string DemoCustomerEmail = "demo@supperapp.com";
    public const string DemoPassword = "Demo@12345";

    private static readonly Guid CustomerId = new("d0000000-0000-0000-0000-000000000001");

    // Ví
    private static readonly Guid CashWalletId = new("d0000000-0000-0000-0000-0000000000a1");
    private static readonly Guid BankWalletId = new("d0000000-0000-0000-0000-0000000000a2");
    private static readonly Guid EWalletId = new("d0000000-0000-0000-0000-0000000000a3");
    private static readonly Guid SavingsWalletId = new("d0000000-0000-0000-0000-0000000000a4");
    private static readonly Guid UsdWalletId = new("d0000000-0000-0000-0000-0000000000a5");

    // Ví tiết kiệm dùng làm mục tiêu — không có entity Goal riêng, xem Wallet.TargetAmount.
    private static readonly Guid EmergencyFundWalletId = new("d0000000-0000-0000-0000-0000000000a6");
    private static readonly Guid PhoneGoalWalletId = new("d0000000-0000-0000-0000-0000000000a7");

    // Nhóm danh mục
    private static readonly Guid EssentialGroupId = new("d0000000-0000-0000-0000-0000000000b1");
    private static readonly Guid LifestyleGroupId = new("d0000000-0000-0000-0000-0000000000b2");
    private static readonly Guid IncomeGroupId = new("d0000000-0000-0000-0000-0000000000b3");
    private static readonly Guid DebtGroupId = new("d0000000-0000-0000-0000-0000000000b4");

    // Danh mục hệ thống
    private static readonly Guid FoodCategoryId = new("d0000000-0000-0000-0000-0000000000c1");
    private static readonly Guid RentCategoryId = new("d0000000-0000-0000-0000-0000000000c2");
    private static readonly Guid TransportCategoryId = new("d0000000-0000-0000-0000-0000000000c3");
    private static readonly Guid ShoppingCategoryId = new("d0000000-0000-0000-0000-0000000000c4");
    private static readonly Guid SalaryCategoryId = new("d0000000-0000-0000-0000-0000000000c5");
    private static readonly Guid BonusCategoryId = new("d0000000-0000-0000-0000-0000000000c6");
    private static readonly Guid BorrowCategoryId = new("d0000000-0000-0000-0000-0000000000c7");

    // Danh mục riêng của khách hàng mẫu
    private static readonly Guid CoffeeCategoryId = new("d0000000-0000-0000-0000-0000000000c8");
    private static readonly Guid BillCategoryId = new("d0000000-0000-0000-0000-0000000000c9");
    private static readonly Guid HealthCategoryId = new("d0000000-0000-0000-0000-0000000000ca");
    private static readonly Guid EntertainCategoryId = new("d0000000-0000-0000-0000-0000000000cb");
    private static readonly Guid KidsCategoryId = new("d0000000-0000-0000-0000-0000000000cc");
    private static readonly Guid EducationCategoryId = new("d0000000-0000-0000-0000-0000000000cd");
    private static readonly Guid InvestCategoryId = new("d0000000-0000-0000-0000-0000000000ce");
    private static readonly Guid SideIncomeCategoryId = new("d0000000-0000-0000-0000-0000000000cf");

    // Vay/Nợ — Đi vay/Thu nợ là tiền vào (TransactionType.Debt), Trả nợ/Cho vay là tiền ra
    // (TransactionType.DebtOut). "Vay mượn" (BorrowCategoryId) giữ nguyên, không đụng tới.
    private static readonly Guid BorrowMoneyCategoryId = new("d0000000-0000-0000-0000-0000000000dc");
    private static readonly Guid RepayDebtCategoryId = new("d0000000-0000-0000-0000-0000000000dd");
    private static readonly Guid LendMoneyCategoryId = new("d0000000-0000-0000-0000-0000000000de");
    private static readonly Guid CollectDebtCategoryId = new("d0000000-0000-0000-0000-0000000000df");

    // Danh mục con của "Ăn uống" — minh hoạ danh mục cha/con (tối đa 2 cấp) cho màn chọn
    // danh mục lúc thêm giao dịch. Không gán vào giao dịch mẫu nào để không phải chụp
    // lại các fixture tổng thu/chi đã có.
    private static readonly Guid BreakfastCategoryId = new("d0000000-0000-0000-0000-0000000000da");
    private static readonly Guid GroceryCategoryId = new("d0000000-0000-0000-0000-0000000000db");

    private static readonly Guid MonthlyPlanId = new("d0000000-0000-0000-0000-0000000000e1");
    private static readonly Guid YearlyPlanId = new("d0000000-0000-0000-0000-0000000000e2");
    private static readonly Guid BankLinkingPlanId = new("d0000000-0000-0000-0000-0000000000e3");

    private readonly AppDbContext _context;
    private readonly Func<string, string> _hashPassword;

    public DemoDataSeeder(AppDbContext context, Func<string, string> hashPassword)
    {
        _context = context;
        _hashPassword = hashPassword;
    }

    public async Task<DemoSeedResult> SeedAsync(CancellationToken cancellationToken = default)
    {
        var now = DateTime.UtcNow;
        var thisMonth = new DateTime(now.Year, now.Month, 1, 0, 0, 0, DateTimeKind.Utc);
        var lastMonth = thisMonth.AddMonths(-1);

        await ClearDemoDataAsync(cancellationToken);

        var customer = await UpsertCustomerAsync(now, cancellationToken);
        await UpsertCatalogAsync(now, cancellationToken);

        var wallets = BuildWallets(now);
        _context.Wallets.AddRange(wallets);

        var transactions = BuildTransactions(thisMonth, lastMonth, now);
        _context.Transactions.AddRange(transactions);

        var budgets = BuildBudgets(thisMonth, now);
        _context.Budgets.AddRange(budgets);

        _context.RecurringRules.AddRange(BuildRecurringRule(thisMonth, now), BuildInternetBill(now));
        _context.Reminders.AddRange(BuildReminders(now));

        await UpsertPlansAsync(now, cancellationToken);
        _context.Subscriptions.Add(BuildSubscription(now));

        await _context.SaveChangesAsync(cancellationToken);

        return new DemoSeedResult(
            Email: customer.Email,
            Password: DemoPassword,
            CustomerId: customer.Id,
            Wallets: wallets.Count,
            Transactions: transactions.Count,
            Budgets: budgets.Count);
    }

    /// <summary>
    /// Xoá dữ liệu của lần seed trước. Thứ tự theo chiều phụ thuộc khoá ngoại; dùng
    /// IgnoreQueryFilters để dọn cả bản ghi đã xoá mềm.
    /// </summary>
    private async Task ClearDemoDataAsync(CancellationToken cancellationToken)
    {
        var walletIds = await _context.Wallets
            .IgnoreQueryFilters()
            .Where(w => w.CustomerId == CustomerId)
            .Select(w => w.Id)
            .ToListAsync(cancellationToken);

        await _context.Transactions
            .IgnoreQueryFilters()
            .Where(t => walletIds.Contains(t.WalletId))
            .ExecuteDeleteAsync(cancellationToken);

        await _context.Budgets.Where(b => b.CustomerId == CustomerId).ExecuteDeleteAsync(cancellationToken);
        await _context.RecurringRules.IgnoreQueryFilters()
            .Where(r => r.CustomerId == CustomerId).ExecuteDeleteAsync(cancellationToken);
        await _context.Reminders.Where(r => r.CustomerId == CustomerId).ExecuteDeleteAsync(cancellationToken);
        await _context.Subscriptions.Where(s => s.CustomerId == CustomerId).ExecuteDeleteAsync(cancellationToken);
        await _context.Wallets.IgnoreQueryFilters()
            .Where(w => w.CustomerId == CustomerId).ExecuteDeleteAsync(cancellationToken);
        await _context.Categories.Where(c => c.CustomerId == CustomerId).ExecuteDeleteAsync(cancellationToken);
        await _context.RefreshTokens.Where(t => t.CustomerId == CustomerId).ExecuteDeleteAsync(cancellationToken);

        _context.ChangeTracker.Clear();
    }

    private async Task<Customer> UpsertCustomerAsync(DateTime now, CancellationToken cancellationToken)
    {
        var customer = await _context.Customers.FirstOrDefaultAsync(c => c.Id == CustomerId, cancellationToken);

        if (customer == null)
        {
            customer = new Customer
            {
                Id = CustomerId,
                Email = DemoCustomerEmail,
                FullName = "Nguyễn Văn Demo",
                PhoneNumber = "0901234567",
                Address = "123 Nguyễn Huệ, Quận 1, TP.HCM",
                DateOfBirth = new DateTime(1995, 6, 15, 0, 0, 0, DateTimeKind.Utc),
                EmailVerified = true,
                IsActive = true,
                CreatedAt = now.AddMonths(-6),
                PasswordHash = _hashPassword(DemoPassword)
            };

            _context.Customers.Add(customer);
        }
        else
        {
            // Đặt lại mật khẩu để lệnh seed luôn cho ra tài khoản đăng nhập được.
            customer.PasswordHash = _hashPassword(DemoPassword);
            customer.IsActive = true;
            customer.UpdatedAt = now;
        }

        await _context.SaveChangesAsync(cancellationToken);
        return customer;
    }

    /// <summary>Nhóm và danh mục hệ thống dùng chung cho mọi người dùng.</summary>
    private async Task UpsertCatalogAsync(DateTime now, CancellationToken cancellationToken)
    {
        var groups = new[]
        {
            new CategoryGroup { Id = EssentialGroupId, Name = "Chi tiêu thiết yếu", Icon = "home", Color = "#EF4444", SortOrder = 1, CreatedAt = now },
            new CategoryGroup { Id = LifestyleGroupId, Name = "Chi tiêu cá nhân", Icon = "shopping_bag", Color = "#8B5CF6", SortOrder = 2, CreatedAt = now },
            new CategoryGroup { Id = IncomeGroupId, Name = "Thu nhập", Icon = "work", Color = "#22C55E", SortOrder = 3, CreatedAt = now },
            new CategoryGroup { Id = DebtGroupId, Name = "Vay/Nợ", Icon = "handshake", Color = "#F59E0B", SortOrder = 4, CreatedAt = now }
        };

        foreach (var group in groups)
        {
            if (!await _context.CategoryGroups.AnyAsync(g => g.Id == group.Id, cancellationToken))
                _context.CategoryGroups.Add(group);
        }

        var categories = new[]
        {
            NewCategory(FoodCategoryId, "Ăn uống", "restaurant", "#F97316", EssentialGroupId, TransactionType.Expense, 1, now),
            NewCategory(RentCategoryId, "Nhà cửa", "home", "#EF4444", EssentialGroupId, TransactionType.Expense, 2, now),
            NewCategory(TransportCategoryId, "Di chuyển", "directions_car", "#0EA5E9", EssentialGroupId, TransactionType.Expense, 3, now),
            NewCategory(ShoppingCategoryId, "Mua sắm", "shopping_bag", "#8B5CF6", LifestyleGroupId, TransactionType.Expense, 4, now),
            NewCategory(SalaryCategoryId, "Lương", "work", "#22C55E", IncomeGroupId, TransactionType.Income, 5, now),
            NewCategory(BonusCategoryId, "Thưởng", "star", "#14B8A6", IncomeGroupId, TransactionType.Income, 6, now),
            NewCategory(BorrowCategoryId, "Vay mượn", "handshake", "#F59E0B", LifestyleGroupId, TransactionType.Debt, 7, now),
            NewCategory(BillCategoryId, "Hoá đơn & Tiện ích", "receipt", "#64748B", EssentialGroupId, TransactionType.Expense, 8, now),
            NewCategory(HealthCategoryId, "Sức khoẻ", "local_hospital", "#10B981", EssentialGroupId, TransactionType.Expense, 9, now),
            NewCategory(EntertainCategoryId, "Giải trí", "movie", "#EC4899", LifestyleGroupId, TransactionType.Expense, 10, now),
            NewCategory(KidsCategoryId, "Con cái", "child_care", "#F472B6", EssentialGroupId, TransactionType.Expense, 11, now),
            NewCategory(EducationCategoryId, "Giáo dục", "school", "#6366F1", LifestyleGroupId, TransactionType.Expense, 12, now),
            NewCategory(InvestCategoryId, "Đầu tư", "trending_up", "#0891B2", LifestyleGroupId, TransactionType.Expense, 13, now),
            NewCategory(SideIncomeCategoryId, "Thu nhập khác", "payments", "#84CC16", IncomeGroupId, TransactionType.Income, 14, now),
            NewCategory(BreakfastCategoryId, "Ăn sáng", "free_breakfast", "#FB923C", EssentialGroupId, TransactionType.Expense, 15,
                now, parentCategoryId: FoodCategoryId),
            NewCategory(GroceryCategoryId, "Đi chợ", "shopping_cart", "#FDBA74", EssentialGroupId, TransactionType.Expense, 16,
                now, parentCategoryId: FoodCategoryId),
            NewCategory(BorrowMoneyCategoryId, "Đi vay", "borrow", "#F59E0B", DebtGroupId, TransactionType.Debt, 17, now),
            NewCategory(CollectDebtCategoryId, "Thu nợ", "collect", "#FBBF24", DebtGroupId, TransactionType.Debt, 18, now),
            NewCategory(RepayDebtCategoryId, "Trả nợ", "repay", "#EF4444", DebtGroupId, TransactionType.DebtOut, 19, now),
            NewCategory(LendMoneyCategoryId, "Cho vay", "lend", "#F97316", DebtGroupId, TransactionType.DebtOut, 20, now)
        };

        foreach (var category in categories)
        {
            if (!await _context.Categories.AnyAsync(c => c.Id == category.Id, cancellationToken))
                _context.Categories.Add(category);
        }

        // Danh mục riêng: chỉ khách hàng mẫu nhìn thấy.
        var coffee = NewCategory(CoffeeCategoryId, "Cà phê", "coffee", "#A855F7", LifestyleGroupId, TransactionType.Expense, 15, now);
        coffee.CustomerId = CustomerId;
        _context.Categories.Add(coffee);

        await _context.SaveChangesAsync(cancellationToken);
    }

    private static Category NewCategory(
        Guid id, string name, string icon, string color, Guid groupId,
        TransactionType type, int sortOrder, DateTime now, Guid? parentCategoryId = null) => new()
        {
            Id = id,
            Name = name,
            Icon = icon,
            Color = color,
            CategoryGroupId = groupId,
            ParentCategoryId = parentCategoryId,
            TransactionType = type,
            SortOrder = sortOrder,
            IsActive = true,
            CreatedAt = now
        };

    private static List<Wallet> BuildWallets(DateTime now) =>
    [
        new()
        {
            Id = CashWalletId, CustomerId = CustomerId, Name = "Tiền mặt", WalletType = WalletType.Cash,
            // Đủ phủ 5 tháng chi tiêu trong dữ liệu mẫu — ví âm tiền trông như lỗi.
            InitialBalance = 12_000_000m, Currency = "VND", Color = "#22C55E", IsDefault = true, CreatedAt = now.AddMonths(-6)
        },
        new()
        {
            Id = BankWalletId, CustomerId = CustomerId, Name = "Vietcombank", WalletType = WalletType.Bank,
            InitialBalance = 15_000_000m, Currency = "VND", Color = "#2563EB", BankName = "Vietcombank", CreatedAt = now.AddMonths(-6)
        },
        new()
        {
            Id = EWalletId, CustomerId = CustomerId, Name = "Momo", WalletType = WalletType.EWallet,
            // Đủ để các khoản chi trong dữ liệu mẫu không đẩy ví xuống âm.
            InitialBalance = 10_000_000m, Currency = "VND", Color = "#DB2777", CreatedAt = now.AddMonths(-5)
        },
        new()
        {
            // Ví tiết kiệm CHÍNH LÀ mục tiêu — không có bản ghi Goal riêng nào khác đi
            // kèm. TargetAmount/TargetDate đặt thẳng lên ví.
            Id = SavingsWalletId, CustomerId = CustomerId, Name = "Mua xe máy", WalletType = WalletType.Savings,
            InitialBalance = 30_000_000m, Currency = "VND", Color = "#F59E0B",
            TargetAmount = 60_000_000m, TargetDate = now.Date.AddMonths(6),
            // Ví tiết kiệm không tính vào tổng chi tiêu hàng ngày.
            ExcludeFromTotal = true, CreatedAt = now.AddMonths(-6)
        },
        new()
        {
            Id = UsdWalletId, CustomerId = CustomerId, Name = "Ví USD", WalletType = WalletType.Bank,
            InitialBalance = 500m, Currency = "USD", Color = "#0EA5E9", CreatedAt = now.AddMonths(-3)
        },
        new()
        {
            // Còn nhiều thời gian, tiến độ khá — minh hoạ thẻ "đang thực hiện".
            Id = EmergencyFundWalletId, CustomerId = CustomerId, Name = "Quỹ dự phòng", WalletType = WalletType.Savings,
            InitialBalance = 18_000_000m, Currency = "VND", Color = "#0D9488",
            TargetAmount = 100_000_000m, TargetDate = now.Date.AddMonths(14),
            ExcludeFromTotal = true, CreatedAt = now.AddMonths(-4)
        },
        new()
        {
            // Hạn đã qua mà chưa đủ tiền — minh hoạ thẻ "quá hạn".
            Id = PhoneGoalWalletId, CustomerId = CustomerId, Name = "Đổi điện thoại", WalletType = WalletType.Savings,
            InitialBalance = 5_556_000m, Currency = "VND", Color = "#DC2626",
            TargetAmount = 20_000_000m, TargetDate = now.Date.AddDays(-12),
            ExcludeFromTotal = true, CreatedAt = now.AddMonths(-8)
        }
    ];

    /// <summary>
    /// Sổ giao dịch trải trên năm tháng để báo cáo và biểu đồ có gì để vẽ.
    /// </summary>
    /// <remarks>
    /// Quy ước hiển thị: <c>Description</c> là **tên danh mục**, <c>Note</c> là ghi chú
    /// người dùng gõ. Danh sách hiện tên ở dòng chính và ghi chú ở dòng nhỏ bên dưới,
    /// nên nhét cùng một câu vào cả hai trường sẽ ra hai dòng giống hệt nhau.
    /// </remarks>
    private static List<Transaction> BuildTransactions(DateTime thisMonth, DateTime lastMonth, DateTime now)
    {
        var list = new List<Transaction>();

        // ---- Ba tháng cũ hơn: đủ dày để báo cáo theo tháng có xu hướng ----
        for (var back = 4; back >= 2; back--)
        {
            var month = thisMonth.AddMonths(-back);

            list.Add(Tx(month.AddDays(0), BankWalletId, SalaryCategoryId, 25_000_000m, TransactionType.Income, now, "Lương tháng " + month.Month));
            list.Add(Tx(month.AddDays(4), BankWalletId, RentCategoryId, 6_000_000m, TransactionType.Expense, now, "Tiền nhà + phí quản lý"));
            list.Add(Tx(month.AddDays(5), BankWalletId, BillCategoryId, 780_000m + back * 40_000m, TransactionType.Expense, now, "Điện nước tháng " + month.Month));
            list.Add(Tx(month.AddDays(7), CashWalletId, FoodCategoryId, 1_150_000m, TransactionType.Expense, now, "Đi chợ tuần 1"));
            list.Add(Tx(month.AddDays(12), EWalletId, TransportCategoryId, 420_000m, TransactionType.Expense, now, "Grab đi làm"));
            list.Add(Tx(month.AddDays(15), CashWalletId, FoodCategoryId, 980_000m, TransactionType.Expense, now, "Đi chợ tuần 3"));
            list.Add(Tx(month.AddDays(18), EWalletId, EntertainCategoryId, 260_000m, TransactionType.Expense, now, "Xem phim cuối tuần"));
            list.Add(Tx(month.AddDays(22), BankWalletId, KidsCategoryId, 1_800_000m, TransactionType.Expense, now, "Học phí con"));
            list.Add(Tx(month.AddDays(25), CashWalletId, CoffeeCategoryId, 145_000m, TransactionType.Expense, now, "Cà phê với khách"));
        }

        // ---- Tháng trước: thêm vài khoản bất thường để so sánh có ý nghĩa ----
        list.Add(Tx(lastMonth.AddDays(0), BankWalletId, SalaryCategoryId, 25_000_000m, TransactionType.Income, now, "Lương tháng " + lastMonth.Month));
        list.Add(Tx(lastMonth.AddDays(2), BankWalletId, SideIncomeCategoryId, 4_200_000m, TransactionType.Income, now, "Nhận job freelance"));
        list.Add(Tx(lastMonth.AddDays(4), BankWalletId, RentCategoryId, 6_000_000m, TransactionType.Expense, now, "Tiền nhà + phí quản lý"));
        list.Add(Tx(lastMonth.AddDays(5), BankWalletId, BillCategoryId, 55_000m, TransactionType.Expense, now, "Youtube ngày 19"));
        list.Add(Tx(lastMonth.AddDays(6), BankWalletId, BillCategoryId, 599_000m, TransactionType.Expense, now, "Phí thường niên thẻ tín dụng"));
        list.Add(Tx(lastMonth.AddDays(9), CashWalletId, FoodCategoryId, 850_000m, TransactionType.Expense, now, "Đi chợ"));
        list.Add(Tx(lastMonth.AddDays(11), BankWalletId, HealthCategoryId, 1_450_000m, TransactionType.Expense, now, "Khám sức khoẻ định kỳ"));
        list.Add(Tx(lastMonth.AddDays(15), EWalletId, TransportCategoryId, 300_000m, TransactionType.Expense, now, "Xăng xe"));
        list.Add(Tx(lastMonth.AddDays(19), BankWalletId, InvestCategoryId, 5_000_000m, TransactionType.Expense, now, "Mua chứng chỉ quỹ", excluded: true));
        list.Add(Tx(lastMonth.AddDays(21), EWalletId, EntertainCategoryId, 390_000m, TransactionType.Expense, now, "Ăn tiệc sinh nhật bạn"));
        list.Add(Tx(lastMonth.AddDays(24), CashWalletId, KidsCategoryId, 290_000m, TransactionType.Expense, now, "Mô hình xe apollo 1:24"));
        list.Add(Tx(lastMonth.AddDays(27), BankWalletId, EducationCategoryId, 1_200_000m, TransactionType.Expense, now, "Khoá học tiếng Anh"));

        // ---- Tháng này ----
        list.Add(Tx(thisMonth.AddDays(0), BankWalletId, SalaryCategoryId, 25_000_000m, TransactionType.Income, now, "Lương tháng " + thisMonth.Month));
        list.Add(Tx(thisMonth.AddDays(1), BankWalletId, BonusCategoryId, 3_000_000m, TransactionType.Income, now, "Thưởng dự án quý"));
        list.Add(Tx(thisMonth.AddDays(4), BankWalletId, RentCategoryId, 6_000_000m, TransactionType.Expense, now, "Tiền nhà + phí quản lý"));
        list.Add(Tx(thisMonth.AddDays(5), CashWalletId, GroceryCategoryId, 1_200_000m, TransactionType.Expense, now, "Đi chợ đầu tháng"));
        list.Add(Tx(thisMonth.AddDays(5), BankWalletId, BillCategoryId, 820_000m, TransactionType.Expense, now, "Điện nước tháng " + thisMonth.Month));
        list.Add(Tx(thisMonth.AddDays(6), CashWalletId, CoffeeCategoryId, 85_000m, TransactionType.Expense, now, "Cà phê với khách"));
        list.Add(Tx(thisMonth.AddDays(6), EWalletId, BillCategoryId, 55_000m, TransactionType.Expense, now, "Youtube ngày 19"));
        list.Add(Tx(thisMonth.AddDays(7), EWalletId, FoodCategoryId, 450_000m, TransactionType.Expense, now, "Ăn trưa văn phòng"));
        list.Add(Tx(thisMonth.AddDays(8), EWalletId, TransportCategoryId, 320_000m, TransactionType.Expense, now, "Grab đi làm"));
        list.Add(Tx(thisMonth.AddDays(9), BankWalletId, InvestCategoryId, 440_000m, TransactionType.Expense, now, "Gói AI 2/12"));
        list.Add(Tx(thisMonth.AddDays(10), BankWalletId, ShoppingCategoryId, 1_500_000m, TransactionType.Expense, now, "Mua áo khoác"));
        list.Add(Tx(thisMonth.AddDays(11), CashWalletId, FoodCategoryId, 188_000m, TransactionType.Expense, now, "Cà thẻ: mắm nha trang 584"));
        list.Add(Tx(thisMonth.AddDays(12), CashWalletId, FoodCategoryId, 680_000m, TransactionType.Expense, now, "Ăn tối gia đình"));
        list.Add(Tx(thisMonth.AddDays(13), EWalletId, HealthCategoryId, 350_000m, TransactionType.Expense, now, "Mua thuốc"));
        // Tính lùi từ hôm nay chứ không theo ngày trong tháng: chạy đầu tháng thì sổ nợ toàn khoản ở tương lai,
        // mà khoản tương lai chưa tính vào số còn nợ nên màn hình trống trơn.
        list.Add(Tx(now.AddDays(-12), CashWalletId, BorrowCategoryId, 2_000_000m, TransactionType.Debt, now, "Mượn tiền mặt", "Minh", now.Date.AddDays(24)));
        list.Add(Tx(now.AddDays(-5), BankWalletId, RepayDebtCategoryId, 1_000_000m, TransactionType.DebtOut, now, "Trả bớt", "Minh"));
        list.Add(Tx(now.AddDays(-3), BankWalletId, CollectDebtCategoryId, 500_000m, TransactionType.Debt, now, "Trả lại một phần", "Lan"));
        list.Add(Tx(now.AddDays(-15), BankWalletId, LendMoneyCategoryId, 1_500_000m, TransactionType.DebtOut, now, "Cho mượn đóng học phí", "Lan", now.Date.AddDays(9)));
        list.Add(Tx(thisMonth.AddDays(15), CashWalletId, KidsCategoryId, 290_000m, TransactionType.Expense, now, "Đồ chơi cho con"));
        list.Add(Tx(thisMonth.AddDays(9), EWalletId, EntertainCategoryId, 240_000m, TransactionType.Expense, now, "Vé xem phim"));

        // Chuyển tiền: hai vế đối ứng cùng TransferGroupId, phải bị loại khỏi thống kê thu/chi.
        var transferGroupId = new Guid("d0000000-0000-0000-0000-0000000000f1");
        var transferDate = thisMonth.AddDays(2);

        list.Add(Transfer(new Guid("d0000000-0000-0000-0000-0000000000f2"), BankWalletId, CashWalletId,
            transferGroupId, TransactionType.TransferOut, 3_000_000m, transferDate, now));
        list.Add(Transfer(new Guid("d0000000-0000-0000-0000-0000000000f3"), CashWalletId, BankWalletId,
            transferGroupId, TransactionType.TransferIn, 3_000_000m, transferDate, now));

        // Chuyển sang ví tiết kiệm — để mục tiêu tiết kiệm có tiến độ nhúc nhích.
        var savingGroupId = new Guid("d0000000-0000-0000-0000-0000000000f4");
        var savingDate = thisMonth.AddDays(3);

        list.Add(Transfer(new Guid("d0000000-0000-0000-0000-0000000000f5"), BankWalletId, SavingsWalletId,
            savingGroupId, TransactionType.TransferOut, 5_000_000m, savingDate, now));
        list.Add(Transfer(new Guid("d0000000-0000-0000-0000-0000000000f6"), SavingsWalletId, BankWalletId,
            savingGroupId, TransactionType.TransferIn, 5_000_000m, savingDate, now));

        // Ví ngoại tệ: phần tổng phải tách theo loại tiền, không quy đổi.
        list.Add(Tx(thisMonth.AddDays(3), UsdWalletId, ShoppingCategoryId, 40m, TransactionType.Expense, now, "Mua sách nước ngoài"));
        list.Add(Tx(thisMonth.AddDays(8), UsdWalletId, InvestCategoryId, 25m, TransactionType.Expense, now, "Phí dịch vụ đám mây"));
        list.Add(Tx(lastMonth.AddDays(14), UsdWalletId, SideIncomeCategoryId, 300m, TransactionType.Income, now, "Thanh toán khách nước ngoài"));

        // Giao dịch đặt trước — sổ giao dịch có kỳ "Tương lai" nên cần khoản nằm sau hiện tại.
        list.Add(Tx(now.AddDays(3), EWalletId, BillCategoryId, 299_000m, TransactionType.Expense, now, "Gia hạn gói cước"));
        list.Add(Tx(now.AddDays(10), BankWalletId, ShoppingCategoryId, 2_500_000m, TransactionType.Expense, now, "Đặt cọc chuyến du lịch"));
        list.Add(Tx(thisMonth.AddMonths(1).AddDays(4), BankWalletId, RentCategoryId, 6_000_000m, TransactionType.Expense, now, "Tiền nhà tháng sau"));

        return list;
    }

    /// <summary>
    /// <paramref name="note"/> là ghi chú người dùng gõ; tên hiển thị lấy từ danh mục.
    /// </summary>
    private static Transaction Tx(
        DateTime date, Guid walletId, Guid categoryId,
        decimal amount, TransactionType type, DateTime now, string note,
        string? counterparty = null, DateTime? dueDate = null, bool excluded = false) => new()
        {
            WalletId = walletId,
            CategoryId = categoryId,
            Description = CategoryNames[categoryId],
            Note = note,
            Counterparty = counterparty,
            DueDate = dueDate,
            ExcludeFromReport = excluded,
            Amount = amount,
            TransactionType = type,
            TransactionDate = date,
            CreatedAt = now
        };

    private static Transaction Transfer(
        Guid id, Guid walletId, Guid counterWalletId, Guid groupId,
        TransactionType type, decimal amount, DateTime date, DateTime now) => new()
        {
            Id = id,
            WalletId = walletId,
            CounterWalletId = counterWalletId,
            TransferGroupId = groupId,
            TransactionType = type,
            Amount = amount,
            // Chuyển tiền không có danh mục nên mô tả chính là tên hiển thị.
            Description = type == TransactionType.TransferOut ? "Chuyển tiền đi" : "Nhận tiền chuyển",
            TransactionDate = date,
            CreatedAt = now
        };

    /// <summary>Tên danh mục dùng làm tên hiển thị của giao dịch.</summary>
    private static readonly Dictionary<Guid, string> CategoryNames = new()
    {
        [FoodCategoryId] = "Ăn uống",
        [GroceryCategoryId] = "Đi chợ",
        [RentCategoryId] = "Nhà cửa",
        [TransportCategoryId] = "Di chuyển",
        [ShoppingCategoryId] = "Mua sắm",
        [SalaryCategoryId] = "Lương",
        [BonusCategoryId] = "Thưởng",
        [BorrowCategoryId] = "Vay mượn",
        [CoffeeCategoryId] = "Cà phê",
        [BillCategoryId] = "Hoá đơn & Tiện ích",
        [HealthCategoryId] = "Sức khoẻ",
        [EntertainCategoryId] = "Giải trí",
        [KidsCategoryId] = "Con cái",
        [EducationCategoryId] = "Giáo dục",
        [InvestCategoryId] = "Đầu tư",
        [SideIncomeCategoryId] = "Thu nhập khác",
        [BorrowMoneyCategoryId] = "Đi vay",
        [CollectDebtCategoryId] = "Thu nợ",
        [RepayDebtCategoryId] = "Trả nợ",
        [LendMoneyCategoryId] = "Cho vay",
    };

    private static List<Budget> BuildBudgets(DateTime thisMonth, DateTime now)
    {
        var lastMonth = thisMonth.AddMonths(-1);
        var thisMonthEnd = thisMonth.AddMonths(1).AddDays(-1);
        var lastMonthEnd = thisMonth.AddDays(-1);

        return
        [
            // Ngân sách theo danh mục, áp dụng cho mọi ví. Lặp lại hàng tháng — chứng
            // minh job nền tự sinh kỳ kế tiếp (xem BudgetService.ProcessRecurringBudgetsInternalAsync).
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d1"), CustomerId = CustomerId,
                CategoryId = FoodCategoryId, Name = "Ăn uống", Currency = "VND", Amount = 4_000_000m,
                PeriodType = BudgetPeriodType.Month, StartDate = thisMonth, EndDate = thisMonthEnd,
                IsRecurring = true, CreatedAt = now
            },
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d2"), CustomerId = CustomerId,
                CategoryId = TransportCategoryId, Name = "Di chuyển", Currency = "VND", Amount = 1_000_000m,
                PeriodType = BudgetPeriodType.Month, StartDate = thisMonth, EndDate = thisMonthEnd, CreatedAt = now
            },
            // Ngân sách bó vào một ví cụ thể.
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d3"), CustomerId = CustomerId,
                CategoryId = ShoppingCategoryId, WalletId = BankWalletId, Name = "Mua sắm (thẻ ngân hàng)",
                Currency = "VND", Amount = 2_000_000m,
                PeriodType = BudgetPeriodType.Month, StartDate = thisMonth, EndDate = thisMonthEnd, CreatedAt = now
            },
            // Ngân sách tổng: không bó danh mục, không bó ví.
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d4"), CustomerId = CustomerId,
                Name = "Tổng chi tiêu tháng", Currency = "VND", Amount = 15_000_000m,
                PeriodType = BudgetPeriodType.Month, StartDate = thisMonth, EndDate = thisMonthEnd, CreatedAt = now
            },
            // Ngân sách bằng ngoại tệ: chứng minh khoản chi USD không lẫn vào hạn mức VND.
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d5"), CustomerId = CustomerId,
                WalletId = UsdWalletId, Name = "Chi tiêu USD", Currency = "USD", Amount = 200m,
                PeriodType = BudgetPeriodType.Month, StartDate = thisMonth, EndDate = thisMonthEnd, CreatedAt = now
            },
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d6"), CustomerId = CustomerId,
                CategoryId = BillCategoryId, Name = "Hoá đơn & Tiện ích", Currency = "VND", Amount = 1_500_000m,
                PeriodType = BudgetPeriodType.Month, StartDate = thisMonth, EndDate = thisMonthEnd, CreatedAt = now
            },
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d7"), CustomerId = CustomerId,
                // Hai danh mục chung một hạn mức.
                CategoryId = EntertainCategoryId, ExtraCategoryIds = [KidsCategoryId], Name = "Giải trí, Con cái",
                Currency = "VND", Amount = 3_300_000m,
                PeriodType = BudgetPeriodType.Month, StartDate = thisMonth, EndDate = thisMonthEnd, CreatedAt = now
            },
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d8"), CustomerId = CustomerId,
                IsRemaining = true, Name = "Các danh mục còn lại", Currency = "VND", Amount = 6_000_000m,
                PeriodType = BudgetPeriodType.Month, StartDate = thisMonth, EndDate = thisMonthEnd, CreatedAt = now
            },
            // Ngân sách của tháng trước: màn hình đổi tháng phải có gì để hiện. Đã sinh kỳ
            // này rồi (HasRecurredForward) nên job nền không tạo trùng với d1 ở trên.
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000d9"), CustomerId = CustomerId,
                CategoryId = FoodCategoryId, Name = "Ăn uống", Currency = "VND", Amount = 4_000_000m,
                PeriodType = BudgetPeriodType.Month, StartDate = lastMonth, EndDate = lastMonthEnd,
                IsRecurring = true, HasRecurredForward = true, CreatedAt = now
            },
            // Ngân sách theo tuần — minh hoạ loại kỳ khác tháng.
            new()
            {
                Id = new Guid("d0000000-0000-0000-0000-0000000000da"), CustomerId = CustomerId,
                CategoryId = CoffeeCategoryId, Name = "Cà phê tuần này", Currency = "VND", Amount = 300_000m,
                PeriodType = BudgetPeriodType.Week, StartDate = WeekStart(now), EndDate = WeekStart(now).AddDays(6),
                IsRecurring = true, CreatedAt = now
            }
        ];
    }

    /// <summary>Thứ Hai của tuần chứa <paramref name="date"/> (ISO), 00:00 UTC.</summary>
    private static DateTime WeekStart(DateTime date)
    {
        var daysSinceMonday = (int)date.DayOfWeek == 0 ? 6 : (int)date.DayOfWeek - 1;
        return new DateTime(date.Year, date.Month, date.Day, 0, 0, 0, DateTimeKind.Utc).AddDays(-daysSinceMonday);
    }

    private static RecurringRule BuildRecurringRule(DateTime thisMonth, DateTime now) => new()
    {
        Id = new Guid("d0000000-0000-0000-0000-0000000000b8"),
        CustomerId = CustomerId,
        WalletId = BankWalletId,
        CategoryId = RentCategoryId,
        Description = "Tiền nhà hàng tháng",
        Amount = 6_000_000m,
        TransactionType = TransactionType.Expense,
        Frequency = RecurrenceFrequency.Monthly,
        DayOfMonth = 5,
        NextRunDate = thisMonth.AddMonths(1).AddDays(4),
        LastRunDate = thisMonth.AddDays(4),
        IsActive = true,
        CreatedAt = now.AddMonths(-6)
    };

    /// <summary>Hoá đơn sắp tới hạn, chưa trả.</summary>
    private static RecurringRule BuildInternetBill(DateTime now) => new()
    {
        Id = new Guid("d0000000-0000-0000-0000-0000000000b9"),
        CustomerId = CustomerId,
        WalletId = BankWalletId,
        CategoryId = BillCategoryId,
        Description = "Internet",
        Amount = 275_000m,
        TransactionType = TransactionType.Expense,
        Frequency = RecurrenceFrequency.Monthly,
        DayOfMonth = DayZone.Vietnam.Today(now.AddDays(2)).Day,
        NextRunDate = now.AddDays(2),
        IsBill = true,
        IsActive = true,
        CreatedAt = now.AddMonths(-2)
    };

    /// <summary>Nhắc nhở đủ ba kiểu: sắp tới, quá hạn, và một cái đã xử lý xong.</summary>
    private static List<Reminder> BuildReminders(DateTime now) =>
    [
        new()
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000ba"),
            CustomerId = CustomerId,
            Title = "Đóng tiền nhà",
            Message = "Nhớ chuyển khoản tiền nhà trước ngày 5",
            ReminderType = ReminderType.Recurring,
            RemindAt = now.AddDays(3),
            IsSent = false,
            IsActive = true,
            CreatedAt = now
        },
        new()
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000bd"),
            CustomerId = CustomerId,
            Title = "Đóng phí bảo hiểm",
            Message = "Gọi tổng đài xác nhận trước khi chuyển",
            ReminderType = ReminderType.Bill,
            RemindAt = now.AddDays(-4),
            IsSent = false,
            IsActive = true,
            CreatedAt = now.AddDays(-20)
        },
        new()
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000be"),
            CustomerId = CustomerId,
            Title = "Rà soát ngân sách tháng",
            Message = null,
            ReminderType = ReminderType.Budget,
            RemindAt = now.AddDays(-9),
            IsSent = true,
            IsActive = true,
            CreatedAt = now.AddDays(-30)
        }
    ];

    private async Task UpsertPlansAsync(DateTime now, CancellationToken cancellationToken)
    {
        var plans = new[]
        {
            new SubscriptionPlan
            {
                Id = MonthlyPlanId, Name = "Premium tháng", Description = "Không giới hạn ví và ngân sách",
                PlanType = "Monthly", Price = 49_000m, DurationDays = 30, SortOrder = 1, IsActive = true,
                MaxDevices = 5, CreatedAt = now
            },
            new SubscriptionPlan
            {
                Id = YearlyPlanId, Name = "Premium năm", Description = "Tiết kiệm 2 tháng so với gói tháng",
                PlanType = "Yearly", Price = 490_000m, DiscountedPrice = 390_000m, DurationDays = 365,
                SortOrder = 2, IsActive = true, MaxDevices = 5, CreatedAt = now
            },
            // Gói riêng cho việc liên kết ví ngân hàng — độc lập với gói Premium ở trên.
            // Không tính vào MaxDevices vì không liên quan tới hạn mức thiết bị.
            new SubscriptionPlan
            {
                Id = BankLinkingPlanId, Name = "Liên kết ngân hàng",
                Description = "Mở khoá liên kết tài khoản ngân hàng vào ví",
                Category = SubscriptionPlanCategories.BankLinking,
                PlanType = "Monthly", Price = 19_000m, DurationDays = 30, SortOrder = 3, IsActive = true,
                CreatedAt = now
            }
        };

        foreach (var plan in plans)
        {
            var existing = await _context.SubscriptionPlans
                .FirstOrDefaultAsync(p => p.Id == plan.Id, cancellationToken);

            if (existing is null)
            {
                _context.SubscriptionPlans.Add(plan);
                continue;
            }

            // Gói đã có thì giữ nguyên giá và mô tả (có thể đã sửa từ web admin), nhưng
            // đồng bộ hạn mức thiết bị — cột này mới thêm nên bản ghi cũ đang là mặc định.
            existing.MaxDevices = plan.MaxDevices;
        }

        await _context.SaveChangesAsync(cancellationToken);
    }

    private static Subscription BuildSubscription(DateTime now) => new()
    {
        Id = new Guid("d0000000-0000-0000-0000-0000000000bb"),
        CustomerId = CustomerId,
        SubscriptionPlanId = MonthlyPlanId,
        StartDate = now.AddDays(-10),
        EndDate = now.AddDays(20),
        Amount = 49_000m,
        PaymentMethod = PaymentMethods.Manual,
        Status = "Active",
        CreatedAt = now.AddDays(-10)
    };
}

public record DemoSeedResult(
    string Email,
    string Password,
    Guid CustomerId,
    int Wallets,
    int Transactions,
    int Budgets);
