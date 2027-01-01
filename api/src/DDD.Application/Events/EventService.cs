using DDD.Common;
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

    public async Task<List<EventDto>> GetMineAsync() =>
        (await _events.GetByCustomerIdAsync(_guard.RequireCustomerId())).Select(Map).ToList();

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
            StartDate = CalendarDay(request.StartDate, "Ngày bắt đầu"),
            EndDate = request.EndDate is { } end ? CalendarDay(end, "Ngày kết thúc") : null,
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
        if (request.StartDate is { } start) entity.StartDate = CalendarDay(start, "Ngày bắt đầu");
        if (request.EndDate is { } end)
            entity.EndDate = end == DateTime.MinValue ? null : CalendarDay(end, "Ngày kết thúc");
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
            ?? throw new KeyNotFoundException("Không tìm thấy sự kiện.");

        _guard.EnsureCustomer(entity.CustomerId);
        return entity;
    }

    private static string CleanName(string? name)
    {
        var clean = name?.Trim() ?? string.Empty;
        if (clean.Length == 0) throw new ArgumentException("Tên sự kiện không được để trống.");
        if (clean.Length > MaxNameLength)
            throw new ArgumentException($"Tên sự kiện không được dài quá {MaxNameLength} ký tự.");

        return clean;
    }

    private static DateTime CalendarDay(DateTime value, string field)
    {
        if (value == default) throw new ArgumentException($"{field} không được để trống.");
        if (value.Kind == DateTimeKind.Unspecified)
            throw new ArgumentException($"{field} phải kèm múi giờ, ví dụ 2026-08-22T00:00:00Z.");

        return value.ToUniversalTime().Date;
    }

    private static void EnsureRange(Event entity)
    {
        if (entity.EndDate < entity.StartDate)
            throw new ArgumentException("Ngày kết thúc phải từ ngày bắt đầu trở đi.");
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
