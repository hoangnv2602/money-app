using DDD.Transactions;

namespace DDD.Application.Tests.Transactions;

/// <summary>Cùng các tình huống với <c>debt_book_test.dart</c> bên app: hai bên phải ra một số.</summary>
public class DebtBalanceTests
{
    private static DebtRow Row(
        TransactionType type, decimal amount, string? name, int day = 1, string currency = "VND", DateTime? due = null) =>
        new(name, currency, type, amount, new DateTime(2026, 12, day, 0, 0, 0, DateTimeKind.Utc), due, Guid.Empty);

    [Fact]
    public void Gộp_tên_viết_khác_nhau_và_trừ_phần_đã_trả()
    {
        var debts = DebtBalance.Of([
            Row(TransactionType.DebtOut, 1500, "lan"),
            Row(TransactionType.Debt, 500, " Lan ", day: 5),
            Row(TransactionType.Debt, 2000, "Minh"),
            Row(TransactionType.DebtOut, 2000, "Minh", day: 3)
        ]);

        Assert.Equal([("Lan", 1000m), ("Minh", 0m)], debts.Select(d => (d.Name, d.Net)));
    }

    [Fact]
    public void Không_cộng_hai_loại_tiền_và_bỏ_khoản_chưa_ghi_tên()
    {
        var debts = DebtBalance.Of([
            Row(TransactionType.DebtOut, 100, "Lan"),
            Row(TransactionType.DebtOut, 40, "Lan", currency: "USD"),
            Row(TransactionType.Debt, 999, null),
            Row(TransactionType.Debt, 999, "  ")
        ]);

        Assert.Equal([("VND", 100m), ("USD", 40m)], debts.Select(d => (d.Currency, d.Net)));
    }

    [Theory]
    [InlineData(99, 1)]
    [InlineData(100, 2)]
    [InlineData(300, null)]
    public void Hạn_trả_là_của_khoản_cũ_nhất_chưa_trả_hết(decimal paid, int? dueMonth)
    {
        DateTime Due(int month) => new(2027, month, 5, 0, 0, 0, DateTimeKind.Utc);

        var debt = Assert.Single(DebtBalance.Of([
            Row(TransactionType.DebtOut, 100, "Lan", day: 1, due: Due(1)),
            Row(TransactionType.DebtOut, 200, "Lan", day: 2, due: Due(2)),
            Row(TransactionType.Debt, paid, "Lan", day: 9)
        ]));

        Assert.Equal(dueMonth, debt.DueDate?.Month);
    }
}
