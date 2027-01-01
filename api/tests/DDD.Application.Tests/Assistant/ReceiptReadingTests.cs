using DDD.Assistant;
using DDD.Categories;
using DDD.Transactions;

namespace DDD.Application.Tests.Assistant;

public class ReceiptReadingTests
{
    private static readonly DateOnly Today = new(2027, 1, 1);
    private static readonly Category Food = new() { Id = Guid.NewGuid(), Name = "Ăn uống", TransactionType = TransactionType.Expense, IsActive = true };
    private static readonly Category Salary = new() { Id = Guid.NewGuid(), Name = "Lương", TransactionType = TransactionType.Income, IsActive = true };

    private static ReceiptDto Parse(string amount, string currency = "\"VND\"", string date = "\"2026-12-31\"", string category = "\"an uong\"") =>
        ReceiptReading.Parse(
            $$"""{"is_receipt":true,"amount":{{amount}},"currency":{{currency}},"date":{{date}},"merchant":" Highlands ","category":{{category}}}""",
            Today, [Food, Salary]);

    [Fact]
    public void Reads_every_field_and_matches_the_category_by_name()
    {
        var receipt = Parse("85000");

        Assert.Equal(85000, receipt.Amount);
        Assert.Equal("VND", receipt.Currency);
        Assert.Equal(new DateOnly(2026, 12, 31), receipt.Date);
        Assert.Equal("Highlands", receipt.Merchant);
        Assert.Equal(Food.Id, receipt.CategoryId);
    }

    [Fact]
    public void Leaves_unreasonable_values_empty()
    {
        Assert.Null(Parse("-5").Amount);
        Assert.Null(Parse("null").Amount);
        Assert.Null(Parse("1", date: "\"2027-02-01\"").Date);
        Assert.Null(Parse("1", date: "\"31/12/2026\"").Date);
        Assert.Null(Parse("1", category: "\"Lương\"").CategoryId);
        Assert.Null(Parse("1", category: "null").CategoryId);
    }

    [Fact]
    public void Keeps_cents_only_for_currencies_that_have_them()
    {
        Assert.Equal(12.35m, Parse("12.349", "\"usd\"").Amount);
        Assert.Equal(85001, Parse("85000.6").Amount);
    }

    [Fact]
    public void Says_so_when_the_photo_is_not_a_receipt() =>
        Assert.Throws<ArgumentException>(() => ReceiptReading.Parse(
            """{"is_receipt":false,"amount":null,"currency":null,"date":null,"merchant":null,"category":null}""", Today, [Food]));
}
