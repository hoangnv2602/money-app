using DDD.Common;
using DDD.RecurringRules;

namespace DDD.Application.Tests.RecurringRules;

/// <summary>
/// Lịch lặp là logic thuần của domain. Điểm quan trọng nhất: mốc ngày trong tháng phải
/// giữ nguyên qua các tháng ngắn, không được trôi dần.
/// </summary>
public class RecurrenceScheduleTests
{
    private static RecurringRule Rule(RecurrenceFrequency frequency, int? dayOfMonth = null) => new()
    {
        Frequency = frequency,
        DayOfMonth = dayOfMonth
    };

    [Theory]
    [InlineData(RecurrenceFrequency.Daily, 1)]
    [InlineData(RecurrenceFrequency.Weekly, 7)]
    [InlineData(RecurrenceFrequency.BiWeekly, 14)]
    public void Day_based_frequencies_just_add_days(RecurrenceFrequency frequency, int expectedDays)
    {
        var current = new DateTime(2026, 8, 15, 9, 0, 0, DateTimeKind.Utc);

        var next = Rule(frequency).CalculateNextRunDate(current, DayZone.Vietnam);

        Assert.Equal(current.AddDays(expectedDays), next);
    }

    [Fact]
    public void Monthly_keeps_the_same_day_of_month()
    {
        var next = Rule(RecurrenceFrequency.Monthly, 5)
            .CalculateNextRunDate(new DateTime(2026, 1, 5, 0, 0, 0, DateTimeKind.Utc), DayZone.Vietnam);

        Assert.Equal(new DateTime(2026, 2, 5, 0, 0, 0, DateTimeKind.Utc), next);
    }

    /// <summary>
    /// Mốc ngày 31 rơi vào tháng 2 thì lùi về ngày cuối tháng, nhưng KHÔNG được nhớ ngày
    /// đã lùi — tháng sau phải quay lại đúng 31. Đây là chỗ cách cũ (cộng 30 ngày) sai.
    /// </summary>
    [Fact]
    public void A_day_31_anchor_survives_short_months()
    {
        var rule = Rule(RecurrenceFrequency.Monthly, 31);

        var february = rule.CalculateNextRunDate(new DateTime(2026, 1, 31, 0, 0, 0, DateTimeKind.Utc), DayZone.Vietnam);
        Assert.Equal(new DateTime(2026, 2, 28, 0, 0, 0, DateTimeKind.Utc), february);

        var march = rule.CalculateNextRunDate(february, DayZone.Vietnam);
        Assert.Equal(new DateTime(2026, 3, 31, 0, 0, 0, DateTimeKind.Utc), march);

        var april = rule.CalculateNextRunDate(march, DayZone.Vietnam);
        Assert.Equal(new DateTime(2026, 4, 30, 0, 0, 0, DateTimeKind.Utc), april);
    }

    [Fact]
    public void A_day_29_anchor_lands_on_feb_29_in_a_leap_year()
    {
        var next = Rule(RecurrenceFrequency.Monthly, 29)
            .CalculateNextRunDate(new DateTime(2028, 1, 29, 0, 0, 0, DateTimeKind.Utc), DayZone.Vietnam);

        Assert.Equal(new DateTime(2028, 2, 29, 0, 0, 0, DateTimeKind.Utc), next);
    }

    [Fact]
    public void Quarterly_adds_three_months()
    {
        var next = Rule(RecurrenceFrequency.Quarterly, 10)
            .CalculateNextRunDate(new DateTime(2026, 11, 10, 0, 0, 0, DateTimeKind.Utc), DayZone.Vietnam);

        Assert.Equal(new DateTime(2027, 2, 10, 0, 0, 0, DateTimeKind.Utc), next);
    }

    [Fact]
    public void Yearly_adds_twelve_months()
    {
        var next = Rule(RecurrenceFrequency.Yearly, 1)
            .CalculateNextRunDate(new DateTime(2026, 3, 1, 0, 0, 0, DateTimeKind.Utc), DayZone.Vietnam);

        Assert.Equal(new DateTime(2027, 3, 1, 0, 0, 0, DateTimeKind.Utc), next);
    }

    [Fact]
    public void Without_an_anchor_the_current_day_is_used()
    {
        var next = Rule(RecurrenceFrequency.Monthly)
            .CalculateNextRunDate(new DateTime(2026, 6, 12, 0, 0, 0, DateTimeKind.Utc), DayZone.Vietnam);

        Assert.Equal(new DateTime(2026, 7, 12, 0, 0, 0, DateTimeKind.Utc), next);
    }

    /// <summary>App gửi 0 giờ Việt Nam của ngày đã chọn, tức 17 giờ hôm trước theo UTC.</summary>
    [Fact]
    public void A_date_picked_at_vietnam_midnight_keeps_its_day()
    {
        var march1 = new DateTime(2026, 2, 28, 17, 0, 0, DateTimeKind.Utc);

        var next = Rule(RecurrenceFrequency.Monthly, 1).CalculateNextRunDate(march1, DayZone.Vietnam);

        Assert.Equal(new DateTime(2026, 3, 31, 17, 0, 0, DateTimeKind.Utc), next);
    }

    /// <summary>0 giờ thứ Hai ở New York là 4 giờ UTC vào mùa hè nhưng 5 giờ UTC vào mùa đông.</summary>
    [Theory]
    [InlineData(RecurrenceFrequency.Weekly, null, "2026-10-26T04:00:00Z", "2026-11-02T05:00:00Z")]
    [InlineData(RecurrenceFrequency.Monthly, 15, "2026-10-15T04:00:00Z", "2026-11-15T05:00:00Z")]
    public void Crossing_daylight_saving_keeps_the_local_time(
        RecurrenceFrequency frequency, int? day, string current, string expected)
    {
        var next = Rule(frequency, day)
            .CalculateNextRunDate(DateTimeOffset.Parse(current).UtcDateTime, DayZone.Of("America/New_York"));

        Assert.Equal(DateTimeOffset.Parse(expected).UtcDateTime, next);
    }

    private static readonly DateTime Due = new(2026, 12, 4, 17, 0, 0, 123, 456, DateTimeKind.Utc);

    private static RecurringRule Bill(DateTime? endDate = null) => new()
    {
        IsBill = true, Frequency = RecurrenceFrequency.Monthly, DayOfMonth = 5, NextRunDate = Due, EndDate = endDate
    };

    [Fact]
    public void Paying_a_bill_moves_it_to_the_next_period_once()
    {
        var bill = Bill();

        // Trình duyệt chỉ giữ tới mili giây.
        Assert.True(bill.CompleteOccurrence(new DateTime(2026, 12, 4, 17, 0, 0, 123, DateTimeKind.Utc), DayZone.Vietnam));
        Assert.False(bill.CompleteOccurrence(Due, DayZone.Vietnam));

        Assert.Equal(Due, bill.LastRunDate);
        Assert.Equal(Due.AddMonths(1), bill.NextRunDate);
        Assert.True(bill.IsActive);
    }

    [Fact]
    public void Changing_the_day_moves_the_pending_bill_within_its_month()
    {
        var bill = Bill();
        bill.DayOfMonth = 31;

        bill.AlignBillToDayOfMonth(DayZone.Vietnam);

        Assert.Equal(Due.AddDays(26), bill.NextRunDate);
    }

    [Fact]
    public void The_last_period_of_a_bill_ends_it()
    {
        var bill = Bill(endDate: Due.AddDays(10));

        Assert.True(bill.CompleteOccurrence(Due, DayZone.Vietnam));

        Assert.False(bill.IsActive);
    }

    [Fact]
    public void An_automatic_rule_is_never_completed_by_hand()
    {
        var rule = Rule(RecurrenceFrequency.Monthly, 5);
        rule.NextRunDate = Due;

        Assert.False(rule.CompleteOccurrence(Due, DayZone.Vietnam));
        Assert.Equal(Due, rule.NextRunDate);
    }
}
