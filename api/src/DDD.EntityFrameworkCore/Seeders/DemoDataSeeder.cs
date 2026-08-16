using DDD.Domain.Entities;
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

    // Nhóm danh mục
    private static readonly Guid EssentialGroupId = new("d0000000-0000-0000-0000-0000000000b1");
    private static readonly Guid LifestyleGroupId = new("d0000000-0000-0000-0000-0000000000b2");
    private static readonly Guid IncomeGroupId = new("d0000000-0000-0000-0000-0000000000b3");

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

    private static readonly Guid MonthlyPlanId = new("d0000000-0000-0000-0000-0000000000e1");
    private static readonly Guid YearlyPlanId = new("d0000000-0000-0000-0000-0000000000e2");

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

        _context.RecurringRules.Add(BuildRecurringRule(thisMonth, now));
        _context.Goals.Add(BuildGoal(now));
        _context.Reminders.Add(BuildReminder(now));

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
        await _context.Goals.Where(g => g.CustomerId == CustomerId).ExecuteDeleteAsync(cancellationToken);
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
            new CategoryGroup { Id = IncomeGroupId, Name = "Thu nhập", Icon = "work", Color = "#22C55E", SortOrder = 3, CreatedAt = now }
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
            NewCategory(BorrowCategoryId, "Vay mượn", "handshake", "#F59E0B", LifestyleGroupId, TransactionType.Debt, 7, now)
        };

        foreach (var category in categories)
        {
            if (!await _context.Categories.AnyAsync(c => c.Id == category.Id, cancellationToken))
                _context.Categories.Add(category);
        }

        // Danh mục riêng: chỉ khách hàng mẫu nhìn thấy.
        var coffee = NewCategory(CoffeeCategoryId, "Cà phê", "coffee", "#A855F7", LifestyleGroupId, TransactionType.Expense, 8, now);
        coffee.CustomerId = CustomerId;
        _context.Categories.Add(coffee);

        await _context.SaveChangesAsync(cancellationToken);
    }

    private static Category NewCategory(
        Guid id, string name, string icon, string color, Guid groupId,
        TransactionType type, int sortOrder, DateTime now) => new()
        {
            Id = id,
            Name = name,
            Icon = icon,
            Color = color,
            CategoryGroupId = groupId,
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
            InitialBalance = 2_000_000m, Currency = "VND", Color = "#22C55E", IsDefault = true, CreatedAt = now.AddMonths(-6)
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
            InitialBalance = 3_000_000m, Currency = "VND", Color = "#DB2777", CreatedAt = now.AddMonths(-5)
        },
        new()
        {
            Id = SavingsWalletId, CustomerId = CustomerId, Name = "Tiết kiệm", WalletType = WalletType.Savings,
            InitialBalance = 30_000_000m, Currency = "VND", Color = "#F59E0B",
            // Ví tiết kiệm không tính vào tổng chi tiêu hàng ngày.
            ExcludeFromTotal = true, CreatedAt = now.AddMonths(-6)
        },
        new()
        {
            Id = UsdWalletId, CustomerId = CustomerId, Name = "Ví USD", WalletType = WalletType.Bank,
            InitialBalance = 500m, Currency = "USD", Color = "#0EA5E9", CreatedAt = now.AddMonths(-3)
        }
    ];

    private static List<Transaction> BuildTransactions(DateTime thisMonth, DateTime lastMonth, DateTime now)
    {
        var list = new List<Transaction>();

        // Tháng trước: đủ một chu kỳ lương - chi tiêu để báo cáo có số liệu so sánh.
        list.Add(Tx(lastMonth.AddDays(0), BankWalletId, SalaryCategoryId, "Lương tháng trước", 25_000_000m, TransactionType.Income, now));
        list.Add(Tx(lastMonth.AddDays(4), BankWalletId, RentCategoryId, "Tiền nhà tháng trước", 6_000_000m, TransactionType.Expense, now));
        list.Add(Tx(lastMonth.AddDays(9), CashWalletId, FoodCategoryId, "Đi chợ", 850_000m, TransactionType.Expense, now));
        list.Add(Tx(lastMonth.AddDays(15), EWalletId, TransportCategoryId, "Xăng xe", 300_000m, TransactionType.Expense, now));

        // Tháng này
        list.Add(Tx(thisMonth.AddDays(0), BankWalletId, SalaryCategoryId, "Lương tháng này", 25_000_000m, TransactionType.Income, now));
        list.Add(Tx(thisMonth.AddDays(1), BankWalletId, BonusCategoryId, "Thưởng dự án", 3_000_000m, TransactionType.Income, now));
        list.Add(Tx(thisMonth.AddDays(4), BankWalletId, RentCategoryId, "Tiền nhà", 6_000_000m, TransactionType.Expense, now));
        list.Add(Tx(thisMonth.AddDays(5), CashWalletId, FoodCategoryId, "Đi chợ đầu tháng", 1_200_000m, TransactionType.Expense, now));
        list.Add(Tx(thisMonth.AddDays(6), CashWalletId, CoffeeCategoryId, "Cà phê với khách", 85_000m, TransactionType.Expense, now));
        list.Add(Tx(thisMonth.AddDays(7), EWalletId, FoodCategoryId, "Ăn trưa văn phòng", 450_000m, TransactionType.Expense, now));
        list.Add(Tx(thisMonth.AddDays(8), EWalletId, TransportCategoryId, "Grab đi làm", 320_000m, TransactionType.Expense, now));
        list.Add(Tx(thisMonth.AddDays(10), BankWalletId, ShoppingCategoryId, "Mua áo khoác", 1_500_000m, TransactionType.Expense, now));
        list.Add(Tx(thisMonth.AddDays(12), CashWalletId, FoodCategoryId, "Ăn tối gia đình", 680_000m, TransactionType.Expense, now));
        list.Add(Tx(thisMonth.AddDays(14), CashWalletId, BorrowCategoryId, "Mượn bạn tiền mặt", 2_000_000m, TransactionType.Debt, now));

        // Chuyển tiền: hai vế đối ứng cùng TransferGroupId, phải bị loại khỏi thống kê thu/chi.
        var transferGroupId = new Guid("d0000000-0000-0000-0000-0000000000f1");
        var transferDate = thisMonth.AddDays(2);

        list.Add(new Transaction
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000f2"),
            WalletId = BankWalletId, CounterWalletId = CashWalletId, TransferGroupId = transferGroupId,
            TransactionType = TransactionType.TransferOut, Amount = 3_000_000m,
            Description = "Chuyển tiền: Vietcombank → Tiền mặt", TransactionDate = transferDate, CreatedAt = now
        });
        list.Add(new Transaction
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000f3"),
            WalletId = CashWalletId, CounterWalletId = BankWalletId, TransferGroupId = transferGroupId,
            TransactionType = TransactionType.TransferIn, Amount = 3_000_000m,
            Description = "Chuyển tiền: Vietcombank → Tiền mặt", TransactionDate = transferDate, CreatedAt = now
        });

        // Giao dịch ở ví ngoại tệ, để kiểm tra phần tổng tách theo loại tiền.
        list.Add(Tx(thisMonth.AddDays(3), UsdWalletId, ShoppingCategoryId, "Mua sách nước ngoài", 40m, TransactionType.Expense, now));

        // Giao dịch đặt trước cho tương lai — sổ giao dịch có kỳ "Tương lai" nên dữ liệu
        // mẫu cần ít nhất một khoản nằm sau thời điểm hiện tại.
        list.Add(Tx(now.AddDays(10), BankWalletId, ShoppingCategoryId, "Đặt cọc chuyến du lịch", 2_500_000m, TransactionType.Expense, now));
        list.Add(Tx(thisMonth.AddMonths(1).AddDays(4), BankWalletId, RentCategoryId, "Tiền nhà tháng sau", 6_000_000m, TransactionType.Expense, now));

        return list;
    }

    private static Transaction Tx(
        DateTime date, Guid walletId, Guid categoryId, string description,
        decimal amount, TransactionType type, DateTime now) => new()
        {
            WalletId = walletId,
            CategoryId = categoryId,
            Description = description,
            Amount = amount,
            TransactionType = type,
            TransactionDate = date,
            CreatedAt = now
        };

    private static List<Budget> BuildBudgets(DateTime thisMonth, DateTime now) =>
    [
        // Ngân sách theo danh mục, áp dụng cho mọi ví.
        new()
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000d1"), CustomerId = CustomerId,
            CategoryId = FoodCategoryId, Name = "Ăn uống", Currency = "VND", Amount = 4_000_000m,
            Month = thisMonth.Month, Year = thisMonth.Year, CreatedAt = now
        },
        new()
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000d2"), CustomerId = CustomerId,
            CategoryId = TransportCategoryId, Name = "Di chuyển", Currency = "VND", Amount = 1_000_000m,
            Month = thisMonth.Month, Year = thisMonth.Year, CreatedAt = now
        },
        // Ngân sách bó vào một ví cụ thể.
        new()
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000d3"), CustomerId = CustomerId,
            CategoryId = ShoppingCategoryId, WalletId = BankWalletId, Name = "Mua sắm (thẻ ngân hàng)",
            Currency = "VND", Amount = 2_000_000m, Month = thisMonth.Month, Year = thisMonth.Year, CreatedAt = now
        },
        // Ngân sách tổng: không bó danh mục, không bó ví.
        new()
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000d4"), CustomerId = CustomerId,
            Name = "Tổng chi tiêu tháng", Currency = "VND", Amount = 15_000_000m,
            Month = thisMonth.Month, Year = thisMonth.Year, CreatedAt = now
        },
        // Ngân sách bằng ngoại tệ: chứng minh khoản chi USD không lẫn vào hạn mức VND.
        new()
        {
            Id = new Guid("d0000000-0000-0000-0000-0000000000d5"), CustomerId = CustomerId,
            WalletId = UsdWalletId, Name = "Chi tiêu USD", Currency = "USD", Amount = 200m,
            Month = thisMonth.Month, Year = thisMonth.Year, CreatedAt = now
        }
    ];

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

    private static Goal BuildGoal(DateTime now) => new()
    {
        Id = new Guid("d0000000-0000-0000-0000-0000000000b9"),
        CustomerId = CustomerId,
        WalletId = SavingsWalletId,
        Name = "Mua xe máy",
        Description = "Tiết kiệm mua xe trong 12 tháng",
        TargetAmount = 60_000_000m,
        TargetDate = now.AddMonths(6),
        Status = GoalStatus.InProgress,
        IsActive = true,
        CreatedAt = now.AddMonths(-6)
    };

    private static Reminder BuildReminder(DateTime now) => new()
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
    };

    private async Task UpsertPlansAsync(DateTime now, CancellationToken cancellationToken)
    {
        var plans = new[]
        {
            new SubscriptionPlan
            {
                Id = MonthlyPlanId, Name = "Premium tháng", Description = "Không giới hạn ví và ngân sách",
                PlanType = "Monthly", Price = 49_000m, DurationDays = 30, SortOrder = 1, IsActive = true, CreatedAt = now
            },
            new SubscriptionPlan
            {
                Id = YearlyPlanId, Name = "Premium năm", Description = "Tiết kiệm 2 tháng so với gói tháng",
                PlanType = "Yearly", Price = 490_000m, DiscountedPrice = 390_000m, DurationDays = 365,
                SortOrder = 2, IsActive = true, CreatedAt = now
            }
        };

        foreach (var plan in plans)
        {
            if (!await _context.SubscriptionPlans.AnyAsync(p => p.Id == plan.Id, cancellationToken))
                _context.SubscriptionPlans.Add(plan);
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
        PaymentMethod = "Stripe",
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
