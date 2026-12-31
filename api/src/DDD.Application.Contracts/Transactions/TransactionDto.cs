namespace DDD.Transactions;

public class TransactionDto
{
    public Guid Id { get; set; }
    public Guid WalletId { get; set; }
    public string? WalletName { get; set; }
    public Guid? CategoryId { get; set; }
    public string? CategoryName { get; set; }
    public string? CategoryIcon { get; set; }
    public string? CategoryColor { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }

    /// <summary>
    /// 1=Income, 2=Expense, 3=Debt, 4=TransferOut, 5=TransferIn, 6=DebtOut,
    /// 7=AdjustmentIncrease, 8=AdjustmentDecrease
    /// </summary>
    public int TransactionType { get; set; }
    public string TransactionTypeName { get; set; } = string.Empty;

    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }

    /// <summary>Người vay hoặc cho vay; chỉ có ở khoản vay/nợ.</summary>
    public string? Counterparty { get; set; }
    public DateTime? DueDate { get; set; }

    /// <summary>Không tính vào báo cáo, ngân sách và tổng thu/chi.</summary>
    public bool ExcludeFromReport { get; set; }
    public Guid? EventId { get; set; }

    /// <summary>Ảnh đính kèm, tải ở <c>/api/transactions/{id}/photos/{photoId}</c>.</summary>
    public IReadOnlyList<Guid> PhotoIds { get; set; } = [];

    /// <summary>Có giá trị ở cả hai vế của một lần chuyển tiền.</summary>
    public Guid? TransferGroupId { get; set; }
    public Guid? CounterWalletId { get; set; }
    public string? CounterWalletName { get; set; }

    public bool IsTransfer { get; set; }

    /// <summary>Giao dịch điều chỉnh số dư (tăng/giảm) — không phải thu nhập/chi tiêu thật.</summary>
    public bool IsAdjustment { get; set; }

    public bool IsRecurring { get; set; }

    /// <summary>Tên người ghi trong ví dùng chung; null khi do chính người đang xem ghi.</summary>
    public string? CreatedByName { get; set; }

    public DateTime CreatedAt { get; set; }
}
