using System.ComponentModel.DataAnnotations;

namespace DDD.Currencies;

public class Currency
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    /// <summary>Mã ISO ba ký tự (VND, USD...) — ví, ngân sách và tỉ giá lưu thẳng chuỗi
    /// này, không có khoá ngoại. Không cho sửa sau khi tạo, xem <c>UpdateCurrencyRequest</c>.</summary>
    [Required]
    [MaxLength(10)]
    public string Code { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [Required]
    [MaxLength(10)]
    public string Symbol { get; set; } = string.Empty;

    /// <summary>Tắt thì client không còn hiện trong bảng chọn khi tạo ví mới, nhưng ví
    /// đã tạo bằng loại tiền này vẫn hoạt động bình thường.</summary>
    public bool IsActive { get; set; } = true;

    public int? SortOrder { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}
