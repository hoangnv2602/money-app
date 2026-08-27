namespace DDD.Transactions;

/// <summary>
/// Loại giao dịch. Lưu xuống DB dưới dạng int nên giá trị số là hợp đồng với client —
/// chỉ được thêm giá trị mới, không đổi số của giá trị cũ.
/// </summary>
public enum TransactionType
{
    /// <summary>Tiền vào ví: lương, thưởng, bán đồ...</summary>
    Income = 1,

    /// <summary>Tiền ra khỏi ví.</summary>
    Expense = 2,

    /// <summary>Vay/nợ. Tiền vào ví nhưng không phải thu nhập — đi vay, thu nợ.</summary>
    Debt = 3,

    /// <summary>Vế trừ tiền của một lần chuyển khoản giữa hai ví.</summary>
    TransferOut = 4,

    /// <summary>Vế cộng tiền của một lần chuyển khoản giữa hai ví.</summary>
    TransferIn = 5,

    /// <summary>Vay/nợ, chiều ngược lại với <see cref="Debt"/>: tiền ra khỏi ví — trả nợ, cho vay.</summary>
    DebtOut = 6
}

public static class TransactionTypeExtensions
{
    /// <summary>
    /// Hai vế của một lần chuyển tiền chỉ dịch chuyển tiền trong nội bộ người dùng,
    /// nên phải loại khỏi mọi thống kê thu/chi.
    /// </summary>
    public static bool IsTransfer(this TransactionType type)
        => type is TransactionType.TransferOut or TransactionType.TransferIn;

    /// <summary>Dấu của giao dịch khi cộng vào số dư ví.</summary>
    public static int BalanceSign(this TransactionType type) => type switch
    {
        TransactionType.Income => 1,
        TransactionType.Debt => 1,
        TransactionType.TransferIn => 1,
        TransactionType.Expense => -1,
        TransactionType.TransferOut => -1,
        TransactionType.DebtOut => -1,
        _ => 0
    };

    public static string DisplayName(this TransactionType type) => type switch
    {
        TransactionType.Income => "Thu nhập",
        TransactionType.Expense => "Chi tiêu",
        TransactionType.Debt => "Vay/Nợ",
        TransactionType.TransferOut => "Chuyển đi",
        TransactionType.TransferIn => "Nhận về",
        TransactionType.DebtOut => "Vay/Nợ",
        _ => "Khác"
    };

    /// <summary>Giá trị hợp lệ khi người dùng tự nhập một giao dịch thường.</summary>
    public static bool IsUserSelectable(this TransactionType type)
        => type is TransactionType.Income or TransactionType.Expense or TransactionType.Debt
            or TransactionType.DebtOut;
}
