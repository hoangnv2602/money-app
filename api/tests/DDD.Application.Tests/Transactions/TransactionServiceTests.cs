using DDD.Abstractions;
using DDD.Categories;
using DDD.Common;
using DDD.Events;
using DDD.Exceptions;
using DDD.Notifications;
using DDD.RecurringRules;
using DDD.Transactions;
using DDD.Customers;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Transactions;

public class TransactionServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICategoryRepository _categories = Substitute.For<ICategoryRepository>();
    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly IEventRepository _events = Substitute.For<IEventRepository>();
    private readonly IRecurringRuleRepository _rules = Substitute.For<IRecurringRuleRepository>();
    private readonly WalletActivityQueue _activity = new();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public TransactionServiceTests()
    {
        _wallets.GetMainCurrencyAsync(default).ReturnsForAnyArgs("VND");
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private TransactionService CreateService() =>
        new(_transactions, _wallets, _categories, _shares, _customers, _events, _rules, _activity, new ResourceGuard(_currentUser, _wallets, _shares));

    private Guid ArrangeWallet(Guid ownerId, string currency = "VND", string name = "Ví")
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet
        {
            Id = walletId,
            CustomerId = ownerId,
            Name = name,
            Currency = currency
        });
        return walletId;
    }

    private Guid ArrangeCategory(TransactionType type, Guid? ownerId = null)
    {
        var categoryId = Guid.NewGuid();
        _categories.GetByIdAsync(categoryId).Returns(new Category
        {
            Id = categoryId,
            CustomerId = ownerId,
            Name = "Danh mục",
            TransactionType = type
        });
        return categoryId;
    }

    [Fact]
    public async Task GetByWalletId_refuses_a_wallet_owned_by_someone_else()
    {
        var walletId = ArrangeWallet(OtherCustomerId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByWalletIdAsync(walletId));

        await _transactions.DidNotReceive().GetByWalletIdAsync(Arg.Any<Guid>(), Arg.Any<int>(), Arg.Any<int>());
    }

    [Fact]
    public async Task GetById_refuses_a_transaction_in_another_customers_wallet()
    {
        var walletId = ArrangeWallet(OtherCustomerId);
        var transactionId = Guid.NewGuid();
        _transactions.GetByIdAsync(transactionId)
            .Returns(new Transaction { Id = transactionId, WalletId = walletId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetByIdAsync(transactionId));
    }

    [Fact]
    public async Task Create_refuses_to_write_into_another_customers_wallet()
    {
        var walletId = ArrangeWallet(OtherCustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_saves_a_transaction_in_our_own_wallet()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));

        var created = await CreateService().CreateAsync(request);

        Assert.Equal(walletId, created.WalletId);
        Assert.Equal("Chi tiêu", created.TransactionTypeName);
        Assert.False(created.IsTransfer);
        await _transactions.Received(1).AddAsync(Arg.Is<Transaction>(t => t.WalletId == walletId));
    }

    private Guid ArrangeEvent(Guid ownerId, Guid? walletId = null)
    {
        var id = Guid.NewGuid();
        _events.GetByIdAsync(id).Returns(new Event { Id = id, CustomerId = ownerId, WalletId = walletId, Name = "Đà Nẵng" });
        return id;
    }

    [Fact]
    public async Task Create_keeps_the_event_and_the_exclude_flag()
    {
        var request = NewExpense(ArrangeWallet(CustomerId), ArrangeCategory(TransactionType.Expense));
        request.ExcludeFromReport = true;
        request.EventId = ArrangeEvent(CustomerId);

        var created = await CreateService().CreateAsync(request);

        Assert.True(created.ExcludeFromReport);
        Assert.Equal(request.EventId, created.EventId);
    }

    [Fact]
    public async Task Create_drops_an_event_that_is_gone_or_belongs_to_someone_else()
    {
        foreach (var eventId in new[] { Guid.NewGuid(), ArrangeEvent(OtherCustomerId) })
        {
            var request = NewExpense(ArrangeWallet(CustomerId), ArrangeCategory(TransactionType.Expense));
            request.EventId = eventId;

            Assert.Null((await CreateService().CreateAsync(request)).EventId);
        }
    }

    private RecurringRule ArrangeBill(Guid ownerId)
    {
        var bill = new RecurringRule
        {
            CustomerId = ownerId, IsBill = true, DayOfMonth = 5,
            NextRunDate = new DateTime(2026, 12, 5, 3, 0, 0, DateTimeKind.Utc)
        };
        _rules.GetByIdAsync(bill.Id).Returns(bill);
        return bill;
    }

    [Fact]
    public async Task Create_pays_the_bill_before_the_single_save()
    {
        var bill = ArrangeBill(CustomerId);
        var due = bill.NextRunDate;
        DateTime? paidWhenSaved = null;
        _transactions.AddAsync(Arg.Do<Transaction>(_ => paidWhenSaved = bill.LastRunDate));

        var request = NewExpense(ArrangeWallet(CustomerId), ArrangeCategory(TransactionType.Expense));
        (request.BillId, request.BillDueDate) = (bill.Id, due);
        await CreateService().CreateAsync(request);

        Assert.Equal(due, paidWhenSaved);
        Assert.Equal(due.AddMonths(1), bill.NextRunDate);
    }

    /// <summary>Tiền đã chi thật, nên hoá đơn không còn hay của người khác thì vẫn phải ghi.</summary>
    [Fact]
    public async Task Create_still_records_when_the_bill_is_gone_or_belongs_to_someone_else()
    {
        var foreign = ArrangeBill(OtherCustomerId);
        foreach (var billId in new[] { Guid.NewGuid(), foreign.Id })
        {
            var request = NewExpense(ArrangeWallet(CustomerId), ArrangeCategory(TransactionType.Expense));
            (request.BillId, request.BillDueDate) = (billId, foreign.NextRunDate);
            await CreateService().CreateAsync(request);
        }

        await _transactions.Received(2).AddAsync(Arg.Any<Transaction>());
        Assert.Null(foreign.LastRunDate);
    }

    /// <summary>Người được chia sẻ ví chỉ gắn được sự kiện của đúng ví đó, không phải sự kiện riêng của chủ ví.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task Ghi_vào_ví_dùng_chung_thì_chỉ_giữ_sự_kiện_của_ví_đó(bool ofThisWallet)
    {
        var walletId = ArrangeSharedWallet(WalletSharePermission.Write);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));
        request.EventId = ArrangeEvent(OtherCustomerId, ofThisWallet ? walletId : null);

        Assert.Equal(ofThisWallet ? request.EventId : null, (await CreateService().CreateAsync(request)).EventId);
    }

    [Fact]
    public async Task Update_leaves_the_event_alone_unless_told_to_clear_it()
    {
        var eventId = ArrangeEvent(CustomerId);
        var transaction = new Transaction
        {
            Id = Guid.NewGuid(),
            WalletId = ArrangeWallet(CustomerId),
            Amount = 10,
            TransactionType = TransactionType.Expense,
            EventId = eventId,
            ExcludeFromReport = true,
        };
        _transactions.GetByIdAsync(transaction.Id).Returns(transaction);

        var kept = await CreateService().UpdateAsync(transaction.Id, new UpdateTransactionRequest { Amount = 20 });
        Assert.Equal(eventId, kept.EventId);
        Assert.True(kept.ExcludeFromReport);

        var cleared = await CreateService().UpdateAsync(
            transaction.Id, new UpdateTransactionRequest { EventId = Guid.Empty, ExcludeFromReport = false });
        Assert.Null(cleared.EventId);
        Assert.False(cleared.ExcludeFromReport);
    }

    [Fact]
    public async Task Create_rejects_a_negative_amount()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));
        request.Amount = -1;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_rejects_a_category_of_the_wrong_type()
    {
        var walletId = ArrangeWallet(CustomerId);
        // Danh mục thu nhập ("Lương") không dùng được cho một khoản chi.
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Income));

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_rejects_another_customers_private_category()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense, OtherCustomerId));

        await Assert.ThrowsAsync<KeyNotFoundException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_rejects_a_regular_type_without_a_category()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));
        request.CategoryId = null;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_saves_a_balance_adjustment_without_a_category()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = new CreateTransactionRequest
        {
            WalletId = walletId,
            CategoryId = null,
            Description = "Điều chỉnh số dư",
            Amount = 20_000,
            TransactionType = (int)TransactionType.AdjustmentIncrease,
            TransactionDate = DateTime.UtcNow
        };

        var created = await CreateService().CreateAsync(request);

        Assert.Null(created.CategoryId);
        Assert.True(created.IsAdjustment);
        Assert.False(created.IsTransfer);
        await _transactions.Received(1).AddAsync(
            Arg.Is<Transaction>(t => t.TransactionType == TransactionType.AdjustmentIncrease && t.CategoryId == null));
    }

    [Fact]
    public async Task Create_rejects_a_balance_adjustment_with_a_category()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = new CreateTransactionRequest
        {
            WalletId = walletId,
            CategoryId = ArrangeCategory(TransactionType.Expense),
            Description = "Điều chỉnh số dư",
            Amount = 20_000,
            TransactionType = (int)TransactionType.AdjustmentDecrease,
            TransactionDate = DateTime.UtcNow
        };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));

        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Create_refuses_a_transfer_type_because_transfers_have_their_own_endpoint()
    {
        var walletId = ArrangeWallet(CustomerId);
        var request = NewExpense(walletId, ArrangeCategory(TransactionType.Expense));
        request.TransactionType = (int)TransactionType.TransferOut;

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));
    }

    [Fact]
    public async Task Transfer_writes_two_matching_legs()
    {
        var from = ArrangeWallet(CustomerId, name: "Tiền mặt");
        var to = ArrangeWallet(CustomerId, name: "Ngân hàng");

        var transfer = await CreateService().CreateTransferAsync(new CreateTransferRequest
        {
            FromWalletId = from,
            ToWalletId = to,
            Amount = 500_000,
            TransactionDate = DateTime.UtcNow
        });

        Assert.Equal(transfer.Outgoing.TransferGroupId, transfer.Incoming.TransferGroupId);
        Assert.Equal((int)TransactionType.TransferOut, transfer.Outgoing.TransactionType);
        Assert.Equal((int)TransactionType.TransferIn, transfer.Incoming.TransactionType);
        Assert.Equal(from, transfer.Outgoing.WalletId);
        Assert.Equal(to, transfer.Outgoing.CounterWalletId);
        Assert.Equal(to, transfer.Incoming.WalletId);
        Assert.Equal(from, transfer.Incoming.CounterWalletId);
        Assert.True(transfer.Outgoing.IsTransfer);

        await _transactions.Received(1).AddTransferAsync(
            Arg.Is<Transaction>(t => t.WalletId == from && t.TransactionType == TransactionType.TransferOut),
            Arg.Is<Transaction>(t => t.WalletId == to && t.TransactionType == TransactionType.TransferIn));
    }

    [Fact]
    public async Task Transfer_keeps_client_ids_and_resending_does_not_move_money_twice()
    {
        var stored = new Dictionary<Guid, Transaction>();
        _transactions.GetByIdAsync(Arg.Any<Guid>()).Returns(c => stored.GetValueOrDefault(c.Arg<Guid>()));
        _transactions.When(t => t.AddTransferAsync(Arg.Any<Transaction>(), Arg.Any<Transaction>())).Do(c =>
        {
            foreach (var leg in c.Args().Cast<Transaction>()) stored.Add(leg.Id, leg);
        });
        _currentUser.DeviceId.Returns("may-a");
        var request = new CreateTransferRequest
        {
            OutgoingId = Guid.NewGuid(), IncomingId = Guid.NewGuid(),
            FromWalletId = ArrangeWallet(CustomerId), ToWalletId = ArrangeWallet(CustomerId),
            Amount = 1000, TransactionDate = DateTime.UtcNow
        };

        var first = await CreateService().CreateTransferAsync(request);
        var second = await CreateService().CreateTransferAsync(request);

        Assert.Equal((request.OutgoingId, request.IncomingId, request.OutgoingId),
            (first.Outgoing.Id, first.Incoming.Id, first.TransferGroupId));
        Assert.Equal((first.Outgoing.Id, first.Incoming.Id), (second.Outgoing.Id, second.Incoming.Id));
        await _transactions.Received(1).AddTransferAsync(Arg.Any<Transaction>(), Arg.Any<Transaction>());
        var notices = _activity.TakeActivities();
        Assert.Equal(2, notices.Count);
        Assert.All(notices, n => Assert.True(n is { ActorDeviceId: "may-a", IsTransfer: true }));
    }

    [Fact]
    public async Task Transfer_refuses_only_one_client_id_or_ids_already_used_by_something_else()
    {
        var request = new CreateTransferRequest
        {
            OutgoingId = Guid.NewGuid(), Amount = 1000, TransactionDate = DateTime.UtcNow,
            FromWalletId = ArrangeWallet(CustomerId), ToWalletId = ArrangeWallet(CustomerId)
        };
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateTransferAsync(request));

        request.IncomingId = Guid.NewGuid();
        _transactions.GetByIdAsync(request.OutgoingId.Value).Returns(new Transaction { Id = request.OutgoingId.Value });
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateTransferAsync(request));
    }

    [Fact]
    public async Task Transfer_refuses_a_wallet_owned_by_someone_else()
    {
        var from = ArrangeWallet(CustomerId);
        var to = ArrangeWallet(OtherCustomerId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateTransferAsync(
            new CreateTransferRequest { FromWalletId = from, ToWalletId = to, Amount = 1000 }));

        await _transactions.DidNotReceive().AddTransferAsync(
            Arg.Any<Transaction>(), Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Transfer_refuses_the_same_wallet_on_both_sides()
    {
        var walletId = ArrangeWallet(CustomerId);

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateTransferAsync(
            new CreateTransferRequest { FromWalletId = walletId, ToWalletId = walletId, Amount = 1000 }));
    }

    [Fact]
    public async Task Transfer_between_currencies_requires_an_explicit_converted_amount()
    {
        var from = ArrangeWallet(CustomerId, currency: "VND");
        var to = ArrangeWallet(CustomerId, currency: "USD");

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateTransferAsync(
            new CreateTransferRequest
            {
                FromWalletId = from,
                ToWalletId = to,
                Amount = 1_000_000,
                TransactionDate = DateTime.UtcNow
            }));
    }

    [Fact]
    public async Task Transfer_uses_the_converted_amount_on_the_receiving_leg()
    {
        var from = ArrangeWallet(CustomerId, currency: "VND");
        var to = ArrangeWallet(CustomerId, currency: "USD");

        var transfer = await CreateService().CreateTransferAsync(new CreateTransferRequest
        {
            FromWalletId = from,
            ToWalletId = to,
            Amount = 1_000_000,
            ReceivedAmount = 40,
            TransactionDate = DateTime.UtcNow
        });

        Assert.Equal(1_000_000m, transfer.Outgoing.Amount);
        Assert.Equal(40m, transfer.Incoming.Amount);
    }

    [Fact]
    public async Task Update_refuses_to_touch_one_leg_of_a_transfer()
    {
        var walletId = ArrangeWallet(CustomerId);
        var transactionId = Guid.NewGuid();
        _transactions.GetByIdAsync(transactionId).Returns(new Transaction
        {
            Id = transactionId,
            WalletId = walletId,
            TransferGroupId = Guid.NewGuid(),
            TransactionType = TransactionType.TransferOut
        });

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => CreateService().UpdateAsync(transactionId, new UpdateTransactionRequest { Amount = 1 }));

        await _transactions.DidNotReceive().UpdateAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Delete_checks_ownership_before_deleting()
    {
        var walletId = ArrangeWallet(OtherCustomerId);
        var transactionId = Guid.NewGuid();
        _transactions.GetByIdAsync(transactionId)
            .Returns(new Transaction { Id = transactionId, WalletId = walletId });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(transactionId));

        await _transactions.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    private static CreateTransactionRequest NewExpense(Guid walletId, Guid categoryId) => new()
    {
        WalletId = walletId,
        CategoryId = categoryId,
        Description = "Ăn trưa",
        Amount = 50_000,
        TransactionType = (int)TransactionType.Expense,
        TransactionDate = DateTime.UtcNow
    };

    private Guid ArrangeSharedWallet(WalletSharePermission permission)
    {
        var walletId = ArrangeWallet(OtherCustomerId);
        _shares.GetPermissionAsync(walletId, CustomerId).Returns(permission);
        return walletId;
    }

    private Transaction ArrangeTransaction(Guid walletId, Guid? createdBy, Guid? transferGroup = null)
    {
        var transaction = new Transaction
        {
            WalletId = walletId, Amount = 10, Description = "x", CreatedByCustomerId = createdBy,
            TransactionType = TransactionType.Expense, TransferGroupId = transferGroup
        };
        _transactions.GetByIdAsync(transaction.Id).Returns(transaction);
        return transaction;
    }

    private static CreateTransactionRequest Spend(Guid walletId, Guid? categoryId, int type = 2) => new()
    {
        WalletId = walletId, CategoryId = categoryId, Amount = 10, Description = "x",
        TransactionType = type, TransactionDate = DateTime.UtcNow
    };

    [Fact]
    public async Task Quyền_ghi_thì_ghi_được_và_ký_tên_người_ghi()
    {
        var walletId = ArrangeSharedWallet(WalletSharePermission.Write);

        await CreateService().CreateAsync(Spend(walletId, ArrangeCategory(TransactionType.Expense)));

        await _transactions.Received(1).AddAsync(Arg.Is<Transaction>(t => t.CreatedByCustomerId == CustomerId));
    }

    [Fact]
    public async Task Chỉ_xem_thì_không_ghi_được()
    {
        var walletId = ArrangeSharedWallet(WalletSharePermission.View);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            CreateService().CreateAsync(Spend(walletId, ArrangeCategory(TransactionType.Expense))));
        await _transactions.DidNotReceive().AddAsync(Arg.Any<Transaction>());
    }

    [Fact]
    public async Task Người_được_chia_sẻ_không_điều_chỉnh_được_số_dư()
    {
        var walletId = ArrangeSharedWallet(WalletSharePermission.Write);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            CreateService().CreateAsync(Spend(walletId, null, (int)TransactionType.AdjustmentIncrease)));
    }

    /// <summary>Danh mục riêng của người được mời không tồn tại với chủ ví.</summary>
    [Fact]
    public async Task Ghi_vào_ví_chung_bằng_danh_mục_riêng_của_mình_thì_bị_từ_chối()
    {
        var walletId = ArrangeSharedWallet(WalletSharePermission.Write);
        var mine = ArrangeCategory(TransactionType.Expense, CustomerId);

        await Assert.ThrowsAsync<KeyNotFoundException>(() => CreateService().CreateAsync(Spend(walletId, mine)));
    }

    [Fact]
    public async Task Người_được_chia_sẻ_chỉ_xoá_được_giao_dịch_mình_ghi()
    {
        var walletId = ArrangeSharedWallet(WalletSharePermission.Write);
        var mine = ArrangeTransaction(walletId, CustomerId);
        var oldOwners = ArrangeTransaction(walletId, null);

        await CreateService().DeleteAsync(mine.Id);
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(oldOwners.Id));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            CreateService().UpdateAsync(oldOwners.Id, new UpdateTransactionRequest { Amount = 1 }));

        await _transactions.Received(1).DeleteAsync(mine.Id);
        await _transactions.DidNotReceive().DeleteAsync(oldOwners.Id);
    }

    [Fact]
    public async Task Bị_hạ_xuống_chỉ_xem_thì_không_xoá_được_cả_giao_dịch_mình_từng_ghi()
    {
        var walletId = ArrangeSharedWallet(WalletSharePermission.View);
        var mine = ArrangeTransaction(walletId, CustomerId);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().DeleteAsync(mine.Id));
    }

    [Fact]
    public async Task Chủ_ví_xoá_được_giao_dịch_người_khác_ghi()
    {
        var theirs = ArrangeTransaction(ArrangeWallet(CustomerId), OtherCustomerId);

        await CreateService().DeleteAsync(theirs.Id);

        await _transactions.Received(1).DeleteAsync(theirs.Id);
    }

    [Fact]
    public async Task Không_chuyển_giao_dịch_giữa_ví_của_hai_người()
    {
        var mine = ArrangeTransaction(ArrangeWallet(CustomerId), CustomerId);
        var shared = ArrangeSharedWallet(WalletSharePermission.Write);

        await Assert.ThrowsAsync<ArgumentException>(() =>
            CreateService().UpdateAsync(mine.Id, new UpdateTransactionRequest { WalletId = shared }));
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task Rời_ví_đang_chia_sẻ_thì_để_lại_dấu_cho_lượt_đồng_bộ(bool shared)
    {
        var from = ArrangeWallet(CustomerId);
        var to = ArrangeWallet(CustomerId);
        _shares.HasMembersAsync(from).Returns(shared);
        var transaction = ArrangeTransaction(from, null);

        await CreateService().UpdateAsync(transaction.Id, new UpdateTransactionRequest { WalletId = to });

        Assert.Equal(to, transaction.WalletId);
        Assert.Equal(shared ? from : null, transaction.MovedFromWalletId);
    }

    [Fact]
    public async Task Tên_người_ghi_chỉ_hiện_với_người_khác()
    {
        var walletId = ArrangeWallet(CustomerId);
        _customers.GetNamesAsync(Arg.Any<IReadOnlyCollection<Guid>>())
            .Returns(new Dictionary<Guid, string> { [OtherCustomerId] = "Lan" });
        var gone = Guid.NewGuid();

        var theirs = await CreateService().GetByIdAsync(ArrangeTransaction(walletId, OtherCustomerId).Id);
        var mine = await CreateService().GetByIdAsync(ArrangeTransaction(walletId, CustomerId).Id);
        var deleted = await CreateService().GetByIdAsync(ArrangeTransaction(walletId, gone).Id);

        Assert.Equal("Lan", theirs!.CreatedByName);
        Assert.Null(mine!.CreatedByName);
        Assert.Equal("Tài khoản đã xoá", deleted!.CreatedByName);
    }

    /// <summary>Xem riêng ví chung thì hỏi theo chủ ví; xem gộp thì chỉ tính ví của mình.</summary>
    [Fact]
    public async Task Tổng_của_ví_chung_tính_theo_chủ_ví_còn_xem_gộp_chỉ_tính_ví_mình()
    {
        var shared = ArrangeSharedWallet(WalletSharePermission.View);
        _transactions.GetTotalsAsync(default, default, default, default, default!)
            .ReturnsForAnyArgs(new TransactionTotalsRow(0, 0, 0, 0, 0, 0, 0, 0, 0));

        await CreateService().GetTotalsAsync(shared, null, null);
        await CreateService().GetTotalsAsync(null, null, null);

        await _transactions.Received(1).GetTotalsAsync(OtherCustomerId, shared, null, null, "VND");
        await _transactions.Received(1).GetTotalsAsync(CustomerId, null, null, null, "VND");
    }

    [Fact]
    public async Task Ghi_sửa_xoá_xong_thì_xếp_hàng_báo_cho_người_dùng_chung_ví()
    {
        var walletId = ArrangeWallet(CustomerId);
        var category = ArrangeCategory(TransactionType.Expense);

        await CreateService().CreateAsync(new CreateTransactionRequest
        {
            WalletId = walletId, CategoryId = category, Amount = 50000, Description = "Ăn trưa",
            TransactionType = (int)TransactionType.Expense, TransactionDate = DateTime.UtcNow
        });
        var created = Assert.Single(_activity.TakeActivities());
        Assert.Equal((walletId, CustomerId, WalletActivityKind.Created, -50000m),
            (created.WalletId, created.ActorId, created.Kind, created.SignedAmount));

        var transaction = ArrangeTransaction(walletId, null);
        await CreateService().UpdateAsync(transaction.Id, new UpdateTransactionRequest { Note = "x" });
        await CreateService().DeleteAsync(transaction.Id);
        Assert.Equal([WalletActivityKind.Updated, WalletActivityKind.Deleted],
            _activity.TakeActivities().Select(a => a.Kind));
    }

    [Fact]
    public async Task Chuyển_giao_dịch_sang_ví_khác_thì_ví_cũ_báo_xoá_ví_mới_báo_ghi()
    {
        var from = ArrangeWallet(CustomerId);
        var to = ArrangeWallet(CustomerId);
        var transaction = ArrangeTransaction(from, null);
        var oldAmount = transaction.Amount;

        await CreateService().UpdateAsync(
            transaction.Id, new UpdateTransactionRequest { WalletId = to, Amount = oldAmount + 1 });

        var notices = _activity.TakeActivities();
        Assert.Equal([(from, WalletActivityKind.Deleted), (to, WalletActivityKind.Created)],
            notices.Select(a => (a.WalletId, a.Kind)));
        Assert.Equal([oldAmount, oldAmount + 1], notices.Select(a => Math.Abs(a.SignedAmount!.Value)));
    }

    [Fact]
    public async Task Xoá_giao_dịch_chuyển_tiền_thì_báo_ở_cả_hai_ví()
    {
        var from = ArrangeWallet(CustomerId);
        var to = ArrangeWallet(CustomerId);
        var leg = ArrangeTransaction(from, null);
        leg.TransferGroupId = Guid.NewGuid();
        leg.CounterWalletId = to;

        await CreateService().DeleteAsync(leg.Id);

        Assert.Equal([from, to], _activity.TakeActivities().Select(a => a.WalletId));
    }

    [Fact]
    public async Task Khoản_vay_nợ_giữ_tên_và_hạn_trả_còn_khoản_chi_thì_bỏ()
    {
        var walletId = ArrangeWallet(CustomerId);
        var due = new DateTime(2027, 1, 15, 0, 0, 0, DateTimeKind.Utc);
        CreateTransactionRequest Request(TransactionType type) => new()
        {
            WalletId = walletId, CategoryId = ArrangeCategory(type), Amount = 100, Description = "x",
            TransactionType = (int)type, TransactionDate = DateTime.UtcNow, Counterparty = "  Lan ", DueDate = due
        };

        var loan = await CreateService().CreateAsync(Request(TransactionType.DebtOut));
        var expense = await CreateService().CreateAsync(Request(TransactionType.Expense));

        Assert.Equal(("Lan", due), (loan.Counterparty, loan.DueDate));
        Assert.Null(expense.Counterparty);
        Assert.Null(expense.DueDate);
    }

    [Fact]
    public async Task Sửa_khoản_vay_nợ_để_trống_thì_giữ_nguyên_gửi_giá_trị_rỗng_thì_xoá()
    {
        var loan = new Transaction
        {
            WalletId = ArrangeWallet(CustomerId), Amount = 100, TransactionType = TransactionType.DebtOut,
            Counterparty = "Lan", DueDate = DateTime.UtcNow
        };
        _transactions.GetByIdAsync(loan.Id).Returns(loan);

        await CreateService().UpdateAsync(loan.Id, new UpdateTransactionRequest { Amount = 200 });
        Assert.Equal("Lan", loan.Counterparty);
        Assert.NotNull(loan.DueDate);

        await CreateService().UpdateAsync(loan.Id,
            new UpdateTransactionRequest { Counterparty = "", DueDate = DateTime.MinValue });
        Assert.Null(loan.Counterparty);
        Assert.Null(loan.DueDate);

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().UpdateAsync(
            loan.Id, new UpdateTransactionRequest { Counterparty = new string('a', 101) }));
    }

    [Fact]
    public async Task Gộp_người_trong_sổ_nợ_thì_đổi_mọi_khoản_của_đúng_người_đó()
    {
        var walletId = ArrangeWallet(CustomerId);
        Transaction Loan(string? name) => new()
        {
            WalletId = walletId, Amount = 100, TransactionType = TransactionType.DebtOut, Counterparty = name
        };
        var (first, second, other, unnamed) = (Loan("Анне"), Loan(" анне "), Loan("Lan"), Loan(null));
        _transactions.GetDebtTransactionsAsync(CustomerId).Returns([first, second, other, unnamed]);

        var changed = await CreateService().RenameDebtPersonAsync(new() { Name = "Анне", NewName = " Анна " });

        Assert.Equal(2, changed);
        Assert.Equal(["Анна", "Анна", "Lan", null],
            new[] { first, second, other, unnamed }.Select(t => t.Counterparty));
        await _transactions.Received(1).UpdateManyAsync(
            Arg.Is<IReadOnlyCollection<Transaction>>(list => list.Count == 2));
        Assert.Equal(2, _activity.TakeActivities().Count);
    }

    [Fact]
    public async Task Đổi_tên_trong_sổ_nợ_mà_thiếu_tên_hay_không_có_người_đó_thì_báo_lỗi()
    {
        _transactions.GetDebtTransactionsAsync(CustomerId).Returns([]);
        Task Rename(string from, string to) =>
            CreateService().RenameDebtPersonAsync(new() { Name = from, NewName = to });

        await Assert.ThrowsAsync<ArgumentException>(() => Rename("", "Lan"));
        await Assert.ThrowsAsync<ArgumentException>(() => Rename("Lan", " "));
        await Assert.ThrowsAsync<ArgumentException>(() => Rename("Lan", new string('a', 101)));
        await Assert.ThrowsAsync<KeyNotFoundException>(() => Rename("Lan", "Anna"));
    }
}
