using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using DDD.Categories;
using DDD.Common;
using DDD.Events;
using DDD.RecurringRules;
using DDD.Wallets;

namespace DDD.Transactions;

/// <summary>
/// Giao dịch thu/chi. Luôn thuộc một <see cref="Wallet"/> (ví). Trên UI mobile,
/// danh sách Transaction của một ví gọi là "Sổ giao dịch".
/// </summary>
public class Transaction : ISyncable
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    /// <summary>FK bắt buộc về <see cref="Wallet"/> — mỗi giao dịch phải thuộc một ví.</summary>
    public Guid WalletId { get; set; }
    public Wallet? Wallet { get; set; }

    /// <summary>Null với hai vế của giao dịch chuyển tiền — chuyển tiền không có danh mục.</summary>
    public Guid? CategoryId { get; set; }
    public Category? Category { get; set; }

    [Required]
    [MaxLength(255)]
    public string Description { get; set; } = string.Empty;

    /// <summary>Luôn dương. Dấu khi cộng vào số dư do <see cref="TransactionType"/> quyết định.</summary>
    [Column(TypeName = "decimal(18,2)")]
    public decimal Amount { get; set; }

    public TransactionType TransactionType { get; set; }

    public DateTime TransactionDate { get; set; }

    [MaxLength(500)]
    public string? Note { get; set; }

    /// <summary>
    /// Ghép hai vế <see cref="Entities.TransactionType.TransferOut"/> và
    /// <see cref="Entities.TransactionType.TransferIn"/> của cùng một lần chuyển tiền.
    /// Null với giao dịch thường.
    /// </summary>
    public Guid? TransferGroupId { get; set; }

    /// <summary>Ví ở đầu bên kia của giao dịch chuyển tiền. Null với giao dịch thường.</summary>
    public Guid? CounterWalletId { get; set; }
    public Wallet? CounterWallet { get; set; }

    /// <summary>
    /// Người vay hoặc cho vay, chỉ có ở khoản vay/nợ. Ai còn nợ bao nhiêu được tính từ các
    /// giao dịch cùng tên, không lưu thành bảng riêng: bảng như vậy lệch với ví ngay lần đầu
    /// một khoản bị sửa hay xoá.
    /// </summary>
    [MaxLength(100)]
    public string? Counterparty { get; set; }

    /// <summary>Ngày hẹn trả của khoản vay/nợ (ngày lịch, 00:00 UTC).</summary>
    public DateTime? DueDate { get; set; }

    /// <summary>
    /// Không tính vào báo cáo, ngân sách và tổng thu/chi. Số dư ví vẫn tính: tiền đã ra vào thật.
    /// </summary>
    public bool ExcludeFromReport { get; set; }

    public Guid? EventId { get; set; }
    public Event? Event { get; set; }

    /// <summary>Id các ảnh đính kèm; file nằm ở <c>IPhotoStorage</c>.</summary>
    public List<Guid> PhotoIds { get; set; } = [];

    public Guid? RecurringRuleId { get; set; }
    public RecurringRule? RecurringRule { get; set; }

    /// <summary>Giao dịch do <see cref="RecurringRule"/> sinh ra hay do người dùng nhập tay.</summary>
    [NotMapped]
    public bool IsRecurring => RecurringRuleId.HasValue;

    /// <summary>Hai vế chuyển tiền bị loại khỏi thống kê thu/chi.</summary>
    [NotMapped]
    public bool IsTransfer => TransactionType.IsTransfer();

    /// <summary>
    /// Người ghi giao dịch; null nghĩa là chủ ví. Cố ý không đặt khoá ngoại: người được
    /// chia sẻ xoá tài khoản thì giao dịch họ ghi vẫn phải ở lại ví, và không được biến
    /// thành "do chủ ví ghi".
    /// </summary>
    public Guid? CreatedByCustomerId { get; set; }

    /// <summary>
    /// Ví đang chia sẻ mà giao dịch này vừa rời đi. Người dùng chung ví đó không còn thấy
    /// giao dịch nữa, nên phải có dấu này thì lượt đồng bộ mới biết báo họ xoá.
    /// </summary>
    public Guid? MovedFromWalletId { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    /// <summary>Có giá trị nghĩa là giao dịch đã bị xoá; xem <see cref="ISoftDelete"/>.</summary>
    public DateTime? DeletedAt { get; set; }
}
