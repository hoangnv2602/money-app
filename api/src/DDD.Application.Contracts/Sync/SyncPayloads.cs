namespace DDD.Application.Contracts.Sync;

/// <summary>
/// Dữ liệu gửi xuống khi đồng bộ, khớp đúng các cột mà thiết bị lưu.
///
/// Cố ý tách khỏi DTO của các endpoint thường: DTO kia phục vụ màn hình nên mang theo
/// số liệu đã tính sẵn (số dư, số đã tiêu, phần trăm). Client offline-first tự tính
/// những số đó, gửi kèm chỉ tổ nặng và tạo ra hai nguồn sự thật cho cùng một con số.
/// </summary>
public class WalletSyncDto
{
    public string Name { get; set; } = string.Empty;
    public decimal InitialBalance { get; set; }
    public string Currency { get; set; } = "VND";
    public int WalletType { get; set; }
    public string? BankName { get; set; }
    public string? Color { get; set; }
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public bool ExcludeFromTotal { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class TransactionSyncDto
{
    public Guid WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public int TransactionType { get; set; }
    public DateTime TransactionDate { get; set; }
    public string? Note { get; set; }
    public Guid? TransferGroupId { get; set; }
    public Guid? CounterWalletId { get; set; }
    public bool IsRecurring { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CategorySyncDto
{
    public string Name { get; set; } = string.Empty;
    public string? CategoryGroupName { get; set; }
    public string Icon { get; set; } = "category";
    public string Color { get; set; } = "#2563EB";
    public int TransactionType { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class BudgetSyncDto
{
    public string Name { get; set; } = string.Empty;
    public Guid? WalletId { get; set; }
    public Guid? CategoryId { get; set; }
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "VND";
    public int Month { get; set; }
    public int Year { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}
