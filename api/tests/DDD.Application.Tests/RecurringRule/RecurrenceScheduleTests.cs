using DDD.Domain.Entities;
using RecurringRuleEntity = DDD.Domain.Entities.RecurringRule;

namespace DDD.Application.Tests.RecurringRule;

/// <summary>
/// Lịch lặp là logic thuần của domain. Điểm quan trọng nhất: mốc ngày trong tháng phải
/// giữ nguyên qua các tháng ngắn, không được trôi dần.
/// </summary>
public class RecurrenceScheduleTests
{
    private static RecurringRuleEntity Rule(RecurrenceFrequency frequency, int? dayOfMonth = null) => new()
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

        var next = Rule(frequency).CalculateNextRunDate(current);

        Assert.Equal(current.AddDays(expectedDays), next);
    }

    [Fact]
    public void Monthly_keeps_the_same_day_of_month()
    {
        var next = Rule(RecurrenceFrequency.Monthly, 5)
            .CalculateNextRunDate(new DateTime(2026, 1, 5, 0, 0, 0, DateTimeKind.Utc));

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

        var february = rule.CalculateNextRunDate(new DateTime(2026, 1, 31, 0, 0, 0, DateTimeKind.Utc));
        Assert.Equal(new DateTime(2026, 2, 28, 0, 0, 0, DateTimeKind.Utc), february);

        var march = rule.CalculateNextRunDate(february);
        Assert.Equal(new DateTime(2026, 3, 31, 0, 0, 0, DateTimeKind.Utc), march);

        var april = rule.CalculateNextRunDate(march);
        Assert.Equal(new DateTime(2026, 4, 30, 0, 0, 0, DateTimeKind.Utc), april);
    }

    [Fact]
    public void A_day_29_anchor_lands_on_feb_29_in_a_leap_year()
    {
        var next = Rule(RecurrenceFrequency.Monthly, 29)
            .CalculateNextRunDate(new DateTime(2028, 1, 29, 0, 0, 0, DateTimeKind.Utc));

        Assert.Equal(new DateTime(2028, 2, 29, 0, 0, 0, DateTimeKind.Utc), next);
    }

    [Fact]
    public void Quarterly_adds_three_months()
    {
        var next = Rule(RecurrenceFrequency.Quarterly, 10)
            .CalculateNextRunDate(new DateTime(2026, 11, 10, 0, 0, 0, DateTimeKind.Utc));

        Assert.Equal(new DateTime(2027, 2, 10, 0, 0, 0, DateTimeKind.Utc), next);
    }

    [Fact]
    public void Yearly_adds_twelve_months()
    {
        var next = Rule(RecurrenceFrequency.Yearly, 1)
            .CalculateNextRunDate(new DateTime(2026, 3, 1, 0, 0, 0, DateTimeKind.Utc));

        Assert.Equal(new DateTime(2027, 3, 1, 0, 0, 0, DateTimeKind.Utc), next);
    }

    [Fact]
    public void Without_an_anchor_the_current_day_is_used()
    {
        var next = Rule(RecurrenceFrequency.Monthly)
            .CalculateNextRunDate(new DateTime(2026, 6, 12, 0, 0, 0, DateTimeKind.Utc));

        Assert.Equal(new DateTime(2026, 7, 12, 0, 0, 0, DateTimeKind.Utc), next);
    }
}
