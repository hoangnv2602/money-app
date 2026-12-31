namespace DDD.Transactions;

/// <summary>
/// Tổng thu/chi của một phạm vi bất kỳ (một ví hoặc mọi ví, một khoảng ngày hoặc toàn bộ
/// lịch sử). Tách khỏi overview vì màn hình sổ giao dịch không bị bó theo tháng.
/// </summary>
public class TransactionTotalsDto
{
    public string Currency { get; set; } = "VND";
    public decimal TotalIncome { get; set; }
    public decimal TotalExpense { get; set; }
    public decimal NetAmount { get; set; }

    /// <summary>
    /// Tổng hai vế chuyển ví trong phạm vi. **Không** nằm trong
    /// <see cref="TotalIncome"/>/<see cref="TotalExpense"/>: chuyển tiền giữa hai ví của
    /// cùng một người không phải thu nhập cũng không phải chi tiêu.
    ///
    /// Vẫn trả về vì sổ giao dịch có hiện những dòng đó, và người dùng cần biết vì sao
    /// danh sách có một khoản cộng tiền mà "tiền vào" lại bằng 0.
    /// </summary>
    public decimal TotalTransferIn { get; set; }

    public decimal TotalTransferOut { get; set; }

    /// <summary>
    /// Tổng điều chỉnh số dư tăng/giảm trong phạm vi. Cùng lý do với
    /// <see cref="TotalTransferIn"/>/<see cref="TotalTransferOut"/>: không phải thu nhập
    /// hay chi tiêu thật nên đứng ngoài <see cref="TotalIncome"/>/<see cref="TotalExpense"/>,
    /// nhưng vẫn phải trả về để giải thích được các dòng đó trong sổ giao dịch.
    /// </summary>
    public decimal TotalAdjustmentIncrease { get; set; }

    public decimal TotalAdjustmentDecrease { get; set; }

    /// <summary>Khoản người dùng chọn không tính vào báo cáo, cùng lý do trả về như trên.</summary>
    public decimal TotalExcludedIncome { get; set; }

    public decimal TotalExcludedExpense { get; set; }

    /// <summary>Số giao dịch trong phạm vi, gồm cả hai vế chuyển tiền và điều chỉnh số dư.</summary>
    public int TransactionCount { get; set; }
}
