using DDD.Common;
using DDD.Localization;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.Events;

public class EventService : IEventService
{
    private const int MaxNameLength = 100;

    private readonly IEventRepository _events;
    private readonly IWalletRepository _wallets;
    private readonly ResourceGuard _guard;

    public EventService(IEventRepository events, IWalletRepository wallets, ResourceGuard guard)
    {
        _events = events;
        _wallets = wallets;
        _guard = guard;
    }

    public async Task<List<EventDto>> GetMineAsync()
    {
        var customerId = _guard.RequireCustomerId();
        var mine = (await _events.GetByCustomerIdAsync(customerId)).Select(Map);

        return mine.Concat(await GetSharedAsync(customerId))
            .OrderByDescending(e => e.StartDate)
            .ThenByDescending(e => e.CreatedAt)
            .ToList();
    }

    private async Task<IEnumerable<EventDto>> GetSharedAsync(Guid customerId) =>
        (await _events.GetSharedWithAsync(customerId)).Select(e =>
        {
            var dto = Map(e);
            dto.OwnerName = e.Customer?.FullName ?? string.Empty;
            return dto;
        });

    public async Task<List<EventTotalsDto>> GetTotalsAsync()
    {
        var customerId = _guard.RequireCustomerId();
        var primary = await _wallets.GetMainCurrencyAsync(customerId);

        return (await _events.GetFlowsAsync(customerId))
            .GroupBy(f => f.EventId)
            .Select(g => new EventTotalsDto
            {
                EventId = g.Key,
                Totals = CurrencyTotals.Of(g.Select(f => (f.Currency, f.Type, f.Amount)), primary)
            })
            .ToList();
    }

    public async Task<EventDto?> GetByIdAsync(Guid id)
    {
        var entity = await _events.GetByIdAsync(id);
        if (entity == null) return null;

        if (_guard.ViewerId is { } viewerId && viewerId != entity.CustomerId
            && (await GetSharedAsync(viewerId)).FirstOrDefault(e => e.Id == id) is { } shared)
            return shared;

        _guard.EnsureCustomer(entity.CustomerId);
        return Map(entity);
    }

    public async Task<EventDto> CreateAsync(CreateEventRequest request)
    {
        var customerId = _guard.RequireCustomerId();

        if (request.Id is { } id && await _events.GetByIdAsync(id) is { } existing)
        {
            _guard.EnsureCustomer(existing.CustomerId);
            return Map(existing);
        }

        if (request.WalletId is { } walletId) await _guard.EnsureWalletAsync(walletId);

        var entity = new Event
        {
            Id = request.Id ?? Guid.NewGuid(),
            CustomerId = customerId,
            Name = CleanName(request.Name),
            StartDate = CalendarDay(request.StartDate, Lang.Pick("Ngày bắt đầu", "Start date")),
            EndDate = request.EndDate is { } end ? CalendarDay(end, Lang.Pick("Ngày kết thúc", "End date")) : null,
            WalletId = request.WalletId,
        };
        EnsureRange(entity);

        await _events.AddAsync(entity);
        return Map(entity);
    }

    public async Task<EventDto> UpdateAsync(Guid id, UpdateEventRequest request)
    {
        var entity = await RequireMineAsync(id);

        if (request.WalletId is { } walletId && walletId != Guid.Empty && walletId != entity.WalletId)
            await _guard.EnsureWalletAsync(walletId);

        if (request.Name != null) entity.Name = CleanName(request.Name);
        if (request.StartDate is { } start) entity.StartDate = CalendarDay(start, Lang.Pick("Ngày bắt đầu", "Start date"));
        if (request.EndDate is { } end)
            entity.EndDate = end == DateTime.MinValue ? null : CalendarDay(end, Lang.Pick("Ngày kết thúc", "End date"));
        if (request.WalletId is { } wallet) entity.WalletId = wallet == Guid.Empty ? null : wallet;
        EnsureRange(entity);

        await _events.UpdateAsync(entity);
        return Map(entity);
    }

    public async Task DeleteAsync(Guid id)
    {
        await RequireMineAsync(id);
        await _events.DeleteAsync(id);
    }

    private async Task<Event> RequireMineAsync(Guid id)
    {
        var entity = await _events.GetByIdAsync(id)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy sự kiện.", "Event not found."));

        _guard.EnsureCustomer(entity.CustomerId);
        return entity;
    }

    private static string CleanName(string? name)
    {
        var clean = name?.Trim() ?? string.Empty;
        if (clean.Length == 0) throw new ArgumentException(Lang.Pick(
            "Tên sự kiện không được để trống.",
            "Event name can't be empty."));
        if (clean.Length > MaxNameLength)
            throw new ArgumentException(Lang.Pick(
                $"Tên sự kiện không được dài quá {MaxNameLength} ký tự.",
                $"Event name can't be longer than {MaxNameLength} characters."));

        return clean;
    }

    private static DateTime CalendarDay(DateTime value, string field)
    {
        if (value == default) throw new ArgumentException(Lang.Pick($"{field} không được để trống.", $"{field} can't be empty."));
        if (value.Kind == DateTimeKind.Unspecified)
            throw new ArgumentException(Lang.Pick(
                $"{field} phải kèm múi giờ, ví dụ 2026-08-22T00:00:00Z.",
                $"{field} must include a time zone, for example 2026-08-22T00:00:00Z."));

        return value.ToUniversalTime().Date;
    }

    private static void EnsureRange(Event entity)
    {
        if (entity.EndDate < entity.StartDate)
            throw new ArgumentException(Lang.Pick(
                "Ngày kết thúc phải từ ngày bắt đầu trở đi.",
                "End date can't be before the start date."));
    }

    private static EventDto Map(Event e) => new()
    {
        Id = e.Id,
        Name = e.Name,
        StartDate = e.StartDate,
        EndDate = e.EndDate,
        WalletId = e.WalletId,
        CreatedAt = e.CreatedAt,
    };
}
