using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using DDD.Common;
using DDD.Customers;
using DDD.RecurringRules;
using DDD.Transactions;

namespace DDD.Wallets;

/// <summary>
/// Ví tiền của người dùng. Số dư hiện tại không lưu ở đây mà bằng
/// <see cref="InitialBalance"/> cộng tổng các <see cref="Transaction"/> của ví.
/// </summary>
public class Wallet : ISyncable
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public Guid CustomerId { get; set; }
    public Customer? Customer { get; set; }

    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Số tiền đã có trong ví tại thời điểm tạo ví, trước mọi giao dịch được ghi nhận.
    /// Số dư hiện tại = giá trị này + tổng phát sinh của các giao dịch.
    /// </summary>
    [Column(TypeName = "decimal(18,2)")]
    public decimal InitialBalance { get; set; } = 0;

    [Required]
    [MaxLength(3)]
    public string Currency { get; set; } = "VND";

    [MaxLength(7)]
    public string Color { get; set; } = "#2563EB";

    /// <summary>Tên hình trong bộ icon chung; null = người dùng chưa chọn, client tự hiện theo tên và loại ví.</summary>
    [MaxLength(50)]
    public string? Icon { get; set; }

    public WalletType WalletType { get; set; } = WalletType.Cash;

    [MaxLength(100)]
    public string? BankName { get; set; }

    /// <summary>Ghi chú tự do của người dùng cho ví này, ví dụ mục đích dùng ví.</summary>
    [MaxLength(500)]
    public string? Note { get; set; }

    /// <summary>
    /// Số tiền mục tiêu nếu ví này đang được dùng làm mục tiêu tiết kiệm; null nghĩa là
    /// ví thường, không theo dõi tiến độ. Không có entity Goal riêng: một ví tiết kiệm
    /// CHÍNH LÀ một mục tiêu, gắn thêm số tiền và hạn chót lại lệch khỏi số dư thật của
    /// chính nó lúc người dùng gửi tiền vào.
    /// </summary>
    [Column(TypeName = "decimal(18,2)")]
    public decimal? TargetAmount { get; set; }

    /// <summary>Hạn hoàn thành mục tiêu; null nghĩa là không đặt hạn.</summary>
    public DateTime? TargetDate { get; set; }

    /// <summary>
    /// Hạn mức của thẻ tín dụng, chỉ có ở ví <see cref="WalletType.Credit"/>. Số đang nợ là
    /// phần âm của số dư, nên không lưu riêng.
    /// </summary>
    [Column(TypeName = "decimal(18,2)")]
    public decimal? CreditLimit { get; set; }

    /// <summary>Ngày trong tháng ngân hàng chốt sao kê, 1-31.</summary>
    public int? StatementDay { get; set; }

    /// <summary>Ngày trong tháng phải trả nợ thẻ, 1-31; tháng ngắn hơn thì là ngày cuối tháng.</summary>
    public int? PaymentDueDay { get; set; }

    /// <summary>Hạn trả đã báo gần nhất, để mỗi kỳ chỉ báo một lần.</summary>
    public DateOnly? CreditDueNotifiedFor { get; set; }

    /// <summary>Thứ tự người dùng tự xếp; null = chưa xếp, nằm sau những ví đã xếp.</summary>
    public int? SortOrder { get; set; }

    /// <summary>
    /// Danh mục không dùng ở ví này. Lưu phần bị tắt chứ không lưu phần đang bật, để danh mục
    /// tạo sau này tự có mặt ở mọi ví.
    /// </summary>
    public List<Guid> HiddenCategoryIds { get; set; } = [];

    public bool IsDefault { get; set; } = false;

    /// <summary>False = đã lưu trữ: không ghi giao dịch mới vào nữa, giao dịch cũ vẫn tính.</summary>
    public bool IsActive { get; set; } = true;
    public bool ExcludeFromTotal { get; set; } = false;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    /// <summary>Có giá trị nghĩa là ví đã bị xoá; xem <see cref="ISoftDelete"/>.</summary>
    public DateTime? DeletedAt { get; set; }

    public ICollection<Transaction> Transactions { get; set; } = new List<Transaction>();
    public ICollection<RecurringRule> RecurringRules { get; set; } = new List<RecurringRule>();
}
