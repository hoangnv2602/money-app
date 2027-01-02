using DDD.Abstractions;
using DDD.Common;
using DDD.Customers;
using DDD.Events;
using DDD.Exceptions;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Events;

public class EventServiceTests
{
    private static readonly Guid CustomerId = Guid.NewGuid();
    private static readonly DateTime Start = new(2026, 12, 20, 0, 0, 0, DateTimeKind.Utc);

    private readonly IEventRepository _events = Substitute.For<IEventRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    public EventServiceTests()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.CustomerId.Returns(CustomerId);
    }

    private EventService CreateService() =>
        new(_events, _wallets, new ResourceGuard(_currentUser, _wallets, Substitute.For<IWalletShareRepository>()));

    private Event Arrange(Guid ownerId)
    {
        var entity = new Event { CustomerId = ownerId, Name = "Đà Nẵng", StartDate = Start, EndDate = Start.AddDays(3) };
        _events.GetByIdAsync(entity.Id).Returns(entity);
        return entity;
    }

    [Fact]
    public async Task Create_trims_the_name_and_belongs_to_the_caller()
    {
        var dto = await CreateService().CreateAsync(new CreateEventRequest { Name = "  Đà Nẵng ", StartDate = Start });

        Assert.Equal("Đà Nẵng", dto.Name);
        await _events.Received(1).AddAsync(Arg.Is<Event>(e => e.CustomerId == CustomerId));
    }

    [Fact]
    public async Task Create_sent_twice_keeps_one_event()
    {
        var existing = Arrange(CustomerId);

        var dto = await CreateService().CreateAsync(
            new CreateEventRequest { Id = existing.Id, Name = "Khác", StartDate = Start });

        Assert.Equal(existing.Name, dto.Name);
        await _events.DidNotReceive().AddAsync(Arg.Any<Event>());
    }

    [Theory]
    [InlineData("", 0)]
    [InlineData("   ", 0)]
    [InlineData("Đà Nẵng", -1)]
    public async Task Create_rejects_a_blank_name_or_reversed_dates(string name, int endOffset)
    {
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(
            new CreateEventRequest { Name = name, StartDate = Start, EndDate = Start.AddDays(endOffset) }));
    }

    [Fact]
    public async Task Create_refuses_someone_elses_wallet()
    {
        var walletId = Guid.NewGuid();
        _wallets.GetByIdAsync(walletId).Returns(new Wallet { Id = walletId, CustomerId = Guid.NewGuid() });

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateAsync(
            new CreateEventRequest { Name = "Đà Nẵng", StartDate = Start, WalletId = walletId }));
    }

    [Fact]
    public async Task Reading_changing_and_deleting_someone_elses_event_is_refused()
    {
        var id = Arrange(Guid.NewGuid()).Id;
        var service = CreateService();

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => service.GetByIdAsync(id));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => service.UpdateAsync(id, new UpdateEventRequest()));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => service.DeleteAsync(id));
        await _events.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task Sự_kiện_của_ví_được_chia_sẻ_thì_xem_được_nhưng_không_sửa_xoá_được()
    {
        var mine = new Event { CustomerId = CustomerId, Name = "Của mình", StartDate = Start.AddDays(1) };
        var trip = Arrange(Guid.NewGuid());
        trip.WalletId = Guid.NewGuid();
        trip.Customer = new Customer { FullName = "An" };
        _events.GetByCustomerIdAsync(CustomerId).Returns([mine]);
        _events.GetSharedWithAsync(CustomerId).Returns([trip]);
        var service = CreateService();

        Assert.Equal([("Của mình", null), ("Đà Nẵng", "An")],
            (await service.GetMineAsync()).Select(e => (e.Name, e.OwnerName)));
        Assert.Equal("An", (await service.GetByIdAsync(trip.Id))!.OwnerName);
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => service.UpdateAsync(trip.Id, new UpdateEventRequest()));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => service.DeleteAsync(trip.Id));
    }

    [Fact]
    public async Task Update_can_clear_the_end_date_and_wallet()
    {
        var entity = Arrange(CustomerId);
        entity.WalletId = Guid.NewGuid();

        var dto = await CreateService().UpdateAsync(
            entity.Id, new UpdateEventRequest { EndDate = DateTime.MinValue, WalletId = Guid.Empty });

        Assert.Null(dto.EndDate);
        Assert.Null(dto.WalletId);
        Assert.Equal("Đà Nẵng", dto.Name);
    }

    [Fact]
    public async Task Tổng_của_sự_kiện_tách_theo_loại_tiền()
    {
        _wallets.GetMainCurrencyAsync(default).ReturnsForAnyArgs("VND");
        var trip = Guid.NewGuid();
        _events.GetFlowsAsync(CustomerId).Returns([
            new EventFlowRow(trip, "USD", TransactionType.Expense, 65),
            new EventFlowRow(trip, "VND", TransactionType.Expense, 100),
            new EventFlowRow(trip, "VND", TransactionType.Debt, 20)
        ]);

        var totals = Assert.Single(await CreateService().GetTotalsAsync());

        Assert.Equal(trip, totals.EventId);
        Assert.Equal([("VND", 20m, 100m), ("USD", 0m, 65m)],
            totals.Totals.Select(t => (t.Currency, t.Income, t.Expense)));
    }
}
