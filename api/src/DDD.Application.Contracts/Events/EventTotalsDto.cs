using DDD.Transactions;

namespace DDD.Events;

/// <summary>Đã thu, đã chi của một sự kiện tới lúc này. Sự kiện chưa có khoản nào thì không có mặt.</summary>
public class EventTotalsDto
{
    public Guid EventId { get; set; }
    public List<CurrencyTotalsDto> Totals { get; set; } = [];
}
