using DDD.Subscriptions;
using DDD.Abstractions;
using DDD.Common;
using DDD.Exceptions;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Wallets;

/// <summary>
/// The guard runs inside the service, so these tests exercise the real ResourceGuard
/// rather than a mock — the point is that a service call cannot skip the ownership check.
/// </summary>
public class WalletServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ISubscriptionRepository _subscriptions = Substitute.For<ISubscriptionRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public WalletServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private WalletService CreateService() =>
        new(_wallets, _transactions, _shares, new PlanLimitService(_subscriptions, _wallets), new ResourceGuard(_currentUser, _wallets, _shares));

    private void OwnsWallets(int count) => _wallets.GetByCustomerIdAsync(CustomerId)
        .Returns(Enumerable.Range(0, count).Select(_ => new Wallet { CustomerId = CustomerId }).ToList());

    private void HasPlan(int endsInDays) => _subscriptions
        .GetActiveByCustomerIdAsync(CustomerId, SubscriptionPlanCategories.App)
        .Returns(new Subscription { CustomerId = CustomerId, EndDate = DateTime.UtcNow.AddDays(endsInDays) });

    private static CreateWalletRequest NewWallet(Guid? id = null) =>
        new() { Id = id, Name = "Ví mới", WalletType = (int)WalletType.Cash };

    [Fact]
    public async Task Goi_mien_phi_tao_duoc_vi_thu_hai_va_bi_chan_o_vi_thu_ba()
    {
        OwnsWallets(1);
        await CreateService().CreateAsync(CustomerId, NewWallet());
        await _wallets.Received(1).AddAsync(Arg.Any<Wallet>());

        OwnsWallets(2);
        await Assert.ThrowsAsync<PlanLimitReachedException>(() => CreateService().CreateAsync(CustomerId, NewWallet()));
        await _wallets.Received(1).AddAsync(Arg.Any<Wallet>());
    }

    [Fact]
    public async Task Co_premium_thi_khong_gioi_han_vi_con_het_han_thi_bi_chan()
    {
        OwnsWallets(9);
        HasPlan(endsInDays: 1);
        await CreateService().CreateAsync(CustomerId, NewWallet());

        HasPlan(endsInDays: -1);
        await Assert.ThrowsAsync<PlanLimitReachedException>(() => CreateService().CreateAsync(CustomerId, NewWallet()));
    }

    [Fact]
    public async Task Vi_co_nguoi_khac_ghi_thi_bao_de_hien_ten_nguoi_ghi()
    {
        var mine = new Wallet { Id = Guid.NewGuid(), CustomerId = CustomerId };
        var together = new Wallet { Id = Guid.NewGuid(), CustomerId = CustomerId };
        _wallets.GetByCustomerIdAsync(CustomerId).Returns([mine, together]);
        _shares.GetAcceptedByCustomerAsync(CustomerId).Returns([]);
        _transactions.GetWalletIdsWithOtherRecordersAsync(CustomerId).Returns(new HashSet<Guid> { together.Id });

        var wallets = await CreateService().GetByCustomerIdAsync(CustomerId);

        Assert.Equal([together.Id], wallets.Where(w => w.HasOtherRecorders).Select(w => w.Id));
    }

    /// <summary>App gửi lại lệnh tạo ví thứ hai vì rớt mạng: ví đã có rồi, không được báo hết hạn mức.</summary>
    [Fact]
    public async Task Gui_lai_lenh_tao_vi_da_co_thi_khong_tinh_la_vuot_han_muc()
    {
        var id = Guid.NewGuid();
        OwnsWallets(2);
        _wallets.GetByIdAsync(id).Returns(new Wallet { Id = id, CustomerId = CustomerId });

        Assert.Equal(id, (await CreateService().CreateAsync(CustomerId, NewWallet(id))).Id);
    }

    [Fact]
    public async Task GetByCustomerId_refuses_to_list_another_customers_wallets()
    {
        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().GetByCustomerIdAsync(OtherCustomerId));

        await _wallets.DidNotReceive().GetByCustomerIdAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task GetById_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = OtherCustomerId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByIdAsync(walletId));
    }

    [Fact]
    public async Task Balance_adds_the_transactions_to_the_initial_balance()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            Name = "Ví chính",
            InitialBalance = 1_000_000m
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(250_000m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.NotNull(wallet);
        Assert.Equal(1_000_000m, wallet!.InitialBalance);
        Assert.Equal(1_250_000m, wallet.Balance);
    }

    [Fact]
    public async Task A_wallet_with_no_transactions_still_shows_its_initial_balance()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            InitialBalance = 5_000_000m
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.Equal(5_000_000m, wallet!.Balance);
    }

    [Fact]
    public async Task Create_keeps_the_initial_balance_the_customer_entered()
    {
        var request = new CreateWalletRequest { Name = "Ví chính", WalletType = 1, InitialBalance = 2_000_000 };

        var wallet = await CreateService().CreateAsync(CustomerId, request);

        Assert.Equal(2_000_000m, wallet.InitialBalance);
        Assert.Equal(2_000_000m, wallet.Balance);
        await _wallets.Received(1).AddAsync(
            Arg.Is<Wallet>(w => w.CustomerId == CustomerId && w.InitialBalance == 2_000_000m));
    }

    [Fact]
    public async Task Create_refuses_to_create_a_wallet_for_another_customer()
    {
        var request = new CreateWalletRequest { Name = "Ví lạ", WalletType = 1 };

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().CreateAsync(OtherCustomerId, request));

        await _wallets.DidNotReceive().AddAsync(Arg.Any<Wallet>());
    }

    [Fact]
    public async Task Create_rejects_an_unknown_wallet_type()
    {
        var request = new CreateWalletRequest { Name = "Ví lạ", WalletType = 99 };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(CustomerId, request));

        await _wallets.DidNotReceive().AddAsync(Arg.Any<Wallet>());
    }

    [Fact]
    public async Task Delete_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = OtherCustomerId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(walletId));

        await _wallets.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task Create_rejects_a_note_longer_than_500_characters()
    {
        var request = new CreateWalletRequest { Name = "Ví lạ", WalletType = 1, Note = new string('a', 501) };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(CustomerId, request));

        await _wallets.DidNotReceive().AddAsync(Arg.Any<Wallet>());
    }

    [Fact]
    public async Task Update_with_an_empty_string_clears_the_note()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            Note = "Ví để dành đi du lịch"
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        // Null nghĩa là không đổi (quy ước chung của các trường Update*), nên phải gửi
        // chuỗi rỗng mới xoá được ghi chú — đây là chỗ dễ nhầm nhất khi thêm trường mới.
        var wallet = await CreateService().UpdateAsync(walletId, new UpdateWalletRequest { Note = "" });

        Assert.Equal("", wallet.Note);
    }

    [Fact]
    public async Task Update_with_null_note_leaves_the_existing_note_untouched()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            Note = "Ví để dành đi du lịch"
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        var wallet = await CreateService().UpdateAsync(walletId, new UpdateWalletRequest { Name = "Đổi tên" });

        Assert.Equal("Ví để dành đi du lịch", wallet.Note);
    }

    [Fact]
    public async Task Hinh_cua_vi_duoc_luu_va_sua_truong_khac_thi_giu_nguyen()
    {
        var wallet = new Wallet { CustomerId = CustomerId, Icon = "safe" };
        _wallets.GetByIdAsync(wallet.Id).Returns(wallet);
        _transactions.GetNetAmountByWalletIdAsync(wallet.Id, Arg.Any<DayZone>()).Returns(0m);

        Assert.Equal("safe", (await CreateService().UpdateAsync(wallet.Id, new UpdateWalletRequest { Name = "Đổi tên" })).Icon);
        Assert.Equal("gold", (await CreateService().UpdateAsync(wallet.Id, new UpdateWalletRequest { Icon = "gold" })).Icon);
    }

    [Fact]
    public async Task Admins_may_read_any_customers_wallets()
    {
        _currentUser.IsAdmin.Returns(true);
        _currentUser.CustomerId.Returns((Guid?)null);
        _wallets.GetByCustomerIdAsync(OtherCustomerId).Returns(new List<Wallet>());

        var wallets = await CreateService().GetByCustomerIdAsync(OtherCustomerId);

        Assert.Empty(wallets);
        await _wallets.Received(1).GetByCustomerIdAsync(OtherCustomerId);
    }

    /// <summary>
    /// Không có entity Goal riêng — một ví tiết kiệm CHÍNH LÀ một mục tiêu khi có
    /// TargetAmount. Các test dưới đây thay cho GoalServiceTests đã xoá.
    /// </summary>
    [Fact]
    public async Task A_wallet_with_no_target_amount_has_no_goal_fields()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = CustomerId });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.Null(wallet!.ProgressPercent);
        Assert.Null(wallet.RemainingAmount);
        Assert.Null(wallet.GoalStatus);
        Assert.Null(wallet.MonthlyContributionNeeded);
    }

    [Fact]
    public async Task Create_saves_the_target_amount_and_date()
    {
        var targetDate = DateTime.UtcNow.AddMonths(6);
        var request = new CreateWalletRequest
        {
            Name = "Mua xe máy", WalletType = 4, TargetAmount = 60_000_000m, TargetDate = targetDate
        };

        var wallet = await CreateService().CreateAsync(CustomerId, request);

        Assert.Equal(60_000_000m, wallet.TargetAmount);
        Assert.Equal(targetDate, wallet.TargetDate);
        await _wallets.Received(1).AddAsync(
            Arg.Is<Wallet>(w => w.TargetAmount == 60_000_000m && w.TargetDate == targetDate));
    }

    [Fact]
    public async Task Create_treats_a_zero_or_missing_target_amount_as_no_goal()
    {
        var request = new CreateWalletRequest { Name = "Tiền mặt", WalletType = 1, TargetAmount = 0 };

        var wallet = await CreateService().CreateAsync(CustomerId, request);

        Assert.Null(wallet.TargetAmount);
    }

    [Fact]
    public async Task Create_rejects_a_negative_target_amount()
    {
        var request = new CreateWalletRequest { Name = "Ví lạ", WalletType = 4, TargetAmount = -1 };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(CustomerId, request));

        await _wallets.DidNotReceive().AddAsync(Arg.Any<Wallet>());
    }

    [Fact]
    public async Task Progress_percent_is_the_balance_over_the_target_capped_at_100()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            InitialBalance = 30_000_000m,
            TargetAmount = 60_000_000m
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(5_000_000m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.Equal(35_000_000m, wallet!.Balance);
        Assert.Equal(58.33m, wallet.ProgressPercent);
        Assert.Equal(25_000_000m, wallet.RemainingAmount);
        Assert.Equal((int)GoalStatus.InProgress, wallet.GoalStatus);
    }

    [Fact]
    public async Task Reaching_the_target_marks_the_goal_completed_even_past_the_deadline()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            InitialBalance = 20_000_000m,
            TargetAmount = 20_000_000m,
            TargetDate = DateTime.UtcNow.AddDays(-12)
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.Equal(100m, wallet!.ProgressPercent);
        Assert.Equal(0m, wallet.RemainingAmount);
        Assert.Equal((int)GoalStatus.Completed, wallet.GoalStatus);
    }

    [Fact]
    public async Task Missing_the_deadline_without_reaching_the_target_is_expired()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            InitialBalance = 5_556_000m,
            TargetAmount = 20_000_000m,
            TargetDate = DateTime.UtcNow.AddDays(-12)
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        Assert.Equal((int)GoalStatus.Expired, wallet!.GoalStatus);
        Assert.Null(wallet.MonthlyContributionNeeded);
    }

    [Fact]
    public async Task Monthly_contribution_needed_splits_the_remaining_amount_over_the_months_left()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            InitialBalance = 0m,
            TargetAmount = 6_000_000m,
            TargetDate = DateTime.UtcNow.AddDays(60)
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        var wallet = await CreateService().GetByIdAsync(walletId);

        // 60 ngày còn lại -> 2 tháng -> 6tr / 2 = 3tr/tháng.
        Assert.Equal(3_000_000m, wallet!.MonthlyContributionNeeded);
    }

    [Fact]
    public async Task Update_with_zero_clears_the_target_amount()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            TargetAmount = 60_000_000m
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        // 0 nghĩa là "xoá mục tiêu" (quy ước riêng cho trường TargetAmount) — null nghĩa
        // là không đổi, đúng quy ước chung của mọi trường Update*.
        var wallet = await CreateService().UpdateAsync(walletId, new UpdateWalletRequest { TargetAmount = 0 });

        Assert.Null(wallet.TargetAmount);
        Assert.Null(wallet.ProgressPercent);
    }

    [Fact]
    public async Task Update_with_null_target_amount_leaves_the_existing_goal_untouched()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            TargetAmount = 60_000_000m
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        var wallet = await CreateService().UpdateAsync(walletId, new UpdateWalletRequest { Name = "Đổi tên" });

        Assert.Equal(60_000_000m, wallet.TargetAmount);
    }

    [Fact]
    public async Task Update_with_min_value_date_clears_the_deadline()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = CustomerId,
            TargetAmount = 60_000_000m,
            TargetDate = DateTime.UtcNow.AddMonths(6)
        });
        _transactions.GetNetAmountByWalletIdAsync(walletId, Arg.Any<DayZone>()).Returns(0m);

        var wallet = await CreateService().UpdateAsync(
            walletId, new UpdateWalletRequest { TargetDate = DateTime.MinValue });

        Assert.Null(wallet.TargetDate);
        Assert.Null(wallet.DaysLeft);
    }

    [Fact]
    public async Task Update_rejects_a_negative_target_amount()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = CustomerId });

        await Assert.ThrowsAsync<ArgumentException>(() =>
            CreateService().UpdateAsync(walletId, new UpdateWalletRequest { TargetAmount = -5 }));
    }

    [Fact]
    public async Task Ví_được_chia_sẻ_có_trong_danh_sách_nhưng_không_vào_tổng()
    {
        var mine = new Wallet { CustomerId = CustomerId, Name = "Mình", InitialBalance = 100 };
        var theirs = new Wallet
        {
            CustomerId = OtherCustomerId, Name = "Chung", InitialBalance = 900, IsDefault = true,
            Customer = new DDD.Customers.Customer { FullName = "Lan" }
        };
        _wallets.GetByCustomerIdAsync(CustomerId).Returns(new[] { mine });
        _transactions.GetNetAmountByWalletIdsAsync(default!, default!)
            .ReturnsForAnyArgs(new Dictionary<Guid, decimal>());
        _shares.GetAcceptedByCustomerAsync(CustomerId).Returns(new[]
        {
            new WalletShare { WalletId = theirs.Id, Wallet = theirs, Permission = WalletSharePermission.View }
        });

        var wallets = await CreateService().GetByCustomerIdAsync(CustomerId);
        var summary = await CreateService().GetSummaryAsync(CustomerId);

        Assert.Equal(2, wallets.Count);
        Assert.Null(wallets[0].SharePermission);
        Assert.Equal(("Lan", 1, false, true, 900m), (wallets[1].OwnerName, wallets[1].SharePermission,
            wallets[1].IsDefault, wallets[1].ExcludeFromTotal, wallets[1].Balance));
        Assert.Equal(100, Assert.Single(summary.Totals).Total);
    }

    private Wallet Existing(WalletType type = WalletType.Cash)
    {
        var wallet = new Wallet { CustomerId = CustomerId, WalletType = type, IsDefault = true };
        _wallets.GetByIdAsync(wallet.Id).Returns(wallet);
        return wallet;
    }

    [Fact]
    public async Task Vi_tin_dung_phai_co_han_muc_va_tinh_ra_so_con_tieu_duoc()
    {
        CreateWalletRequest Credit(decimal? limit, int? dueDay = null) => new()
        {
            Name = "Visa", WalletType = (int)WalletType.Credit, InitialBalance = -3_000_000,
            CreditLimit = limit, PaymentDueDay = dueDay
        };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(CustomerId, Credit(null)));
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(CustomerId, Credit(0)));
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(CustomerId, Credit(1, dueDay: 32)));

        var wallet = await CreateService().CreateAsync(CustomerId, Credit(20_000_000, dueDay: 31));
        Assert.Equal(17_000_000, wallet.AvailableCredit);
        Assert.NotNull(wallet.NextDueDate);
    }

    [Fact]
    public async Task Vi_thuong_khong_nhan_thong_tin_the()
    {
        var wallet = await CreateService().CreateAsync(CustomerId, new CreateWalletRequest
        {
            Name = "Tiền mặt", WalletType = (int)WalletType.Cash, CreditLimit = 5, PaymentDueDay = 3
        });

        Assert.Null(wallet.CreditLimit);
        Assert.Null(wallet.PaymentDueDay);
    }

    [Fact]
    public async Task Luu_tru_vi_thi_tat_dinh_ky_va_thoi_lam_mac_dinh_con_sua_ten_thi_khong()
    {
        var wallet = Existing();

        await CreateService().UpdateAsync(wallet.Id, new UpdateWalletRequest { Name = "Tên mới" });
        Assert.True(wallet.IsDefault);
        await _wallets.DidNotReceive().DisableRecurringRulesAsync(wallet.Id);

        await CreateService().UpdateAsync(wallet.Id, new UpdateWalletRequest { IsActive = false });
        await CreateService().UpdateAsync(wallet.Id, new UpdateWalletRequest { Name = "Đổi tên khi đã lưu trữ" });
        Assert.False(wallet.IsDefault);
        await _wallets.Received(1).DisableRecurringRulesAsync(wallet.Id);
    }

    [Fact]
    public async Task Danh_muc_tat_o_vi_null_la_giu_nguyen_rong_la_bat_lai_het()
    {
        var wallet = Existing();
        var category = Guid.NewGuid();

        await CreateService().UpdateAsync(wallet.Id, new UpdateWalletRequest { HiddenCategoryIds = [category, category] });
        Assert.Equal([category], wallet.HiddenCategoryIds);

        await CreateService().UpdateAsync(wallet.Id, new UpdateWalletRequest { Name = "x" });
        Assert.Equal([category], wallet.HiddenCategoryIds);

        await CreateService().UpdateAsync(wallet.Id, new UpdateWalletRequest { HiddenCategoryIds = [] });
        Assert.Empty(wallet.HiddenCategoryIds);
    }

    [Theory]
    [InlineData("2026-12-10", 10, "2026-12-10")]
    [InlineData("2026-12-11", 10, "2027-01-10")]
    [InlineData("2027-02-01", 31, "2027-02-28")]
    [InlineData("2027-01-31", 30, "2027-02-28")]
    public void Han_tra_gan_nhat(string today, int day, string expected) =>
        Assert.Equal(DateOnly.Parse(expected), CreditCycle.NextDueDate(DateOnly.Parse(today), day));
}
