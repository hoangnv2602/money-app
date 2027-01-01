using DDD.Localization;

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
    DebtOut = 6,

    /// <summary>
    /// Điều chỉnh số dư ví tăng lên cho khớp thực tế (người dùng gõ số dư đang có, app tự
    /// tính chênh lệch). Không phải thu nhập thật nên loại khỏi thống kê thu/chi, giống
    /// hai vế chuyển ví.
    /// </summary>
    AdjustmentIncrease = 7,

    /// <summary>Đối xứng với <see cref="AdjustmentIncrease"/>: điều chỉnh số dư giảm xuống.</summary>
    AdjustmentDecrease = 8
}

public static class TransactionTypeExtensions
{
    /// <summary>
    /// Hai vế của một lần chuyển tiền chỉ dịch chuyển tiền trong nội bộ người dùng,
    /// nên phải loại khỏi mọi thống kê thu/chi.
    /// </summary>
    public static bool IsTransfer(this TransactionType type)
        => type is TransactionType.TransferOut or TransactionType.TransferIn;

    /// <summary>
    /// Giao dịch điều chỉnh số dư — không phải thu nhập/chi tiêu thật, chỉ để số dư khớp
    /// thực tế, nên cũng phải loại khỏi thống kê thu/chi giống <see cref="IsTransfer"/>.
    /// </summary>
    public static bool IsAdjustment(this TransactionType type)
        => type is TransactionType.AdjustmentIncrease or TransactionType.AdjustmentDecrease;

    /// <summary>Đi vay, thu nợ, trả nợ, cho vay: những loại có người ở đầu bên kia.</summary>
    public static bool IsDebt(this TransactionType type)
        => type is TransactionType.Debt or TransactionType.DebtOut;

    /// <summary>Dấu của giao dịch khi cộng vào số dư ví.</summary>
    public static int BalanceSign(this TransactionType type) => type switch
    {
        TransactionType.Income => 1,
        TransactionType.Debt => 1,
        TransactionType.TransferIn => 1,
        TransactionType.AdjustmentIncrease => 1,
        TransactionType.Expense => -1,
        TransactionType.TransferOut => -1,
        TransactionType.DebtOut => -1,
        TransactionType.AdjustmentDecrease => -1,
        _ => 0
    };

    public static string DisplayName(this TransactionType type) => type switch
    {
        TransactionType.Income => Lang.Pick("Thu nhập", "Income"),
        TransactionType.Expense => Lang.Pick("Chi tiêu", "Expense"),
        TransactionType.Debt => Lang.Pick("Vay/Nợ", "Debt"),
        TransactionType.TransferOut => Lang.Pick("Chuyển đi", "Transfer out"),
        TransactionType.TransferIn => Lang.Pick("Nhận về", "Transfer in"),
        TransactionType.DebtOut => Lang.Pick("Vay/Nợ", "Debt"),
        TransactionType.AdjustmentIncrease or TransactionType.AdjustmentDecrease => Lang.Pick(
            "Điều chỉnh số dư",
            "Balance adjustment"),
        _ => Lang.Pick("Khác", "Other")
    };

    /// <summary>Giá trị hợp lệ khi người dùng tự nhập một giao dịch thường, có chọn danh mục.</summary>
    public static bool IsUserSelectable(this TransactionType type)
        => type is TransactionType.Income or TransactionType.Expense or TransactionType.Debt
            or TransactionType.DebtOut;
}
