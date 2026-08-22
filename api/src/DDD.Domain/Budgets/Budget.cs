using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using DDD.Categories;
using DDD.Common;
using DDD.Customers;
using DDD.Transactions;
using DDD.Wallets;

namespace DDD.Budgets;

/// <summary>
/// Hạn mức chi tiêu của một người dùng trong tháng (month, year).
/// Ngân sách thuộc về người dùng chứ không thuộc ví: "Ăn uống 5 triệu/tháng" phải tính
/// mọi khoản ăn uống bất kể trả bằng ví nào. <see cref="WalletId"/> chỉ dùng khi người
/// dùng cố ý bó ngân sách vào một ví.
/// Số đã tiêu không lưu ở đây mà tính từ <see cref="Transaction"/> khi cần.
/// </summary>
public class Budget : ISyncable
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    /// <summary>Null = áp dụng cho mọi ví của người dùng.</summary>
    public Guid? WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Loại tiền của hạn mức. Bắt buộc phải có: số đã tiêu được cộng từ giao dịch của
    /// nhiều ví, mà mỗi ví một loại tiền — không có cột này thì 40 USD sẽ bị cộng thẳng
    /// vào hạn mức tính bằng VND.
    /// </summary>
    [Required]
    [MaxLength(3)]
    public string Currency { get; set; } = "VND";

    [Column(TypeName = "decimal(18,2)")]
    public decimal Amount { get; set; }

    public int Month { get; set; }
    public int Year { get; set; }

    /// <summary>Null = ngân sách tổng cho cả tháng, không bó theo danh mục.</summary>
    public Guid? CategoryId { get; set; }
    public Category? Category { get; set; }

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    /// <summary>Có giá trị nghĩa là bản ghi đã bị xoá; xem <see cref="ISoftDelete"/>.</summary>
    public DateTime? DeletedAt { get; set; }
}
