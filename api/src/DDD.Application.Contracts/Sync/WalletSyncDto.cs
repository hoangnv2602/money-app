using DDD.Wallets;

namespace DDD.Sync;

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
    public string? Note { get; set; }
    public string? Color { get; set; }
    public string? Icon { get; set; }
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public bool ExcludeFromTotal { get; set; }
    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// Số tiền/hạn mục tiêu nếu ví đang được dùng làm mục tiêu tiết kiệm; null = ví
    /// thường. Gửi thô, không kèm phần trăm/còn thiếu đã tính sẵn — những số đó phụ
    /// thuộc "bây giờ" nên phải tính lại tại máy, gửi kèm là số cũ ngay khi mở app offline.
    /// </summary>
    public decimal? TargetAmount { get; set; }

    public DateTime? TargetDate { get; set; }

    public decimal? CreditLimit { get; set; }
    public int? StatementDay { get; set; }
    public int? PaymentDueDay { get; set; }
    public int? SortOrder { get; set; }
    public List<Guid> HiddenCategoryIds { get; set; } = [];
}
